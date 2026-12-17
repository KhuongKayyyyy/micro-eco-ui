import 'dart:async';

import 'package:dio/dio.dart';
import 'package:ecommerce_app/common/services/secure_storage_service.dart';
import 'package:ecommerce_app/constants/api_path.dart';
import 'package:ecommerce_app/constants/app_env.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Emitted when the session can no longer be used (refresh failed or a guest
/// token was rejected). [wasLoggedIn] is true when a signed-in user lost the
/// session, so the UI can ask them to sign in again.
class SessionExpiredEvent {
  const SessionExpiredEvent({required this.wasLoggedIn});
  final bool wasLoggedIn;
}

/// Holds the backend session (guest or user token pair).
///
/// Uses its own bare [Dio] for guest-token and refresh calls so it never
/// depends on the interceptor that depends on it. Tokens are never logged.
class AuthSession extends GetxService {
  static const String roleUser = 'USER';
  static const String roleAdmin = 'ADMIN';
  static const String roleGuest = 'GUEST';

  final SecureStorageService _storage = SecureStorageService();
  final Dio _http = Dio(
    BaseOptions(
      baseUrl: AppEnv.apiBaseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ),
  );

  final StreamController<SessionExpiredEvent> _expiredController =
      StreamController<SessionExpiredEvent>.broadcast();

  /// True while a USER/ADMIN session is active (for UI).
  final RxBool loggedIn = false.obs;

  String? _accessToken;
  String? _refreshToken;
  String? _role;
  DateTime? _expiresAt;
  String? _userId;
  String? _guestId;

  Future<void>? _refreshing;
  Future<void>? _ensuring;

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  String? get role => _role;
  DateTime? get expiresAt => _expiresAt;
  String? get userId => _userId;
  String? get guestId => _guestId;

  bool get hasToken => (_accessToken ?? '').isNotEmpty;
  bool get isLoggedIn => _role == roleUser || _role == roleAdmin;
  bool get isGuest => hasToken && !isLoggedIn;

  /// Emits when the session expired and was reset to a new guest session.
  Stream<SessionExpiredEvent> get sessionExpired => _expiredController.stream;

  /// Loads the persisted session from secure storage.
  Future<AuthSession> init() async {
    _accessToken = await _storage.get(SecureStorageKey.accessToken);
    _refreshToken = await _storage.get(SecureStorageKey.refreshToken);
    _role = await _storage.get(SecureStorageKey.userRole);
    _userId = await _storage.get(SecureStorageKey.userId);
    _guestId = await _storage.get(SecureStorageKey.guestId);
    final expires = await _storage.get(SecureStorageKey.tokenExpiresAt);
    _expiresAt = expires == null ? null : DateTime.tryParse(expires);
    loggedIn.value = isLoggedIn;
    return this;
  }

  /// Makes sure a token exists: requests a guest token when there is none.
  Future<void> ensureSession() {
    if (hasToken) return Future<void>.value();
    return _ensuring ??= _requestGuestToken().whenComplete(() {
      _ensuring = null;
    });
  }

  /// Stores an auth payload (`AuthResponse` or `TokenResponse` shaped map).
  /// A missing `role` keeps the current role (refresh responses have none).
  Future<void> saveAuth(Map<String, dynamic> auth) async {
    final access = auth['accessToken']?.toString();
    if (access == null || access.isEmpty) return;

    _accessToken = access;
    final refresh = auth['refreshToken']?.toString();
    if (refresh != null && refresh.isNotEmpty) _refreshToken = refresh;

    final newRole = auth['role']?.toString().toUpperCase();
    if (newRole != null && newRole.isNotEmpty) _role = newRole;

    final newUserId = auth['userId']?.toString();
    if (newUserId != null && newUserId.isNotEmpty) {
      _userId = newUserId;
      _guestId = null;
    }

    final expiresIn = auth['expiresIn'];
    final seconds = expiresIn is num
        ? expiresIn.toInt()
        : int.tryParse('${expiresIn ?? ''}');
    _expiresAt =
        seconds == null ? null : DateTime.now().add(Duration(seconds: seconds));

    await _persist();
    loggedIn.value = isLoggedIn;
  }

  /// Removes the whole session (logout). Call [ensureSession] afterwards to
  /// get a new guest token.
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    _role = null;
    _expiresAt = null;
    _userId = null;
    _guestId = null;
    loggedIn.value = false;
    await Future.wait([
      _storage.delete(SecureStorageKey.accessToken),
      _storage.delete(SecureStorageKey.refreshToken),
      _storage.delete(SecureStorageKey.userRole),
      _storage.delete(SecureStorageKey.tokenExpiresAt),
      _storage.delete(SecureStorageKey.userId),
      _storage.delete(SecureStorageKey.guestId),
    ]);
  }

  /// Rotates the token pair with the refresh token. Concurrent callers share
  /// one in-flight request. Returns true when new tokens were saved.
  Future<bool> refreshTokens() async {
    final token = _refreshToken;
    if (token == null || token.isEmpty) return false;
    try {
      await (_refreshing ??= _doRefresh(token).whenComplete(() {
        _refreshing = null;
      }));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Drops the current session, starts a new guest session and notifies
  /// listeners via [sessionExpired].
  Future<void> expireSession() async {
    final wasLoggedIn = isLoggedIn;
    await clear();
    try {
      await ensureSession();
    } catch (e) {
      debugPrint('Could not obtain a guest token after expiry');
    }
    if (!_expiredController.isClosed) {
      _expiredController.add(SessionExpiredEvent(wasLoggedIn: wasLoggedIn));
    }
  }

  Future<void> _requestGuestToken() async {
    final response = await _http.post<dynamic>(ApiPath.authGuestToken);
    final data = response.data;
    if (data is! Map) return;
    final map = Map<String, dynamic>.from(data);
    await saveAuth({...map, 'role': roleGuest});
    final id = map['guestId']?.toString();
    if (id != null && id.isNotEmpty) {
      _guestId = id;
      await _storage.save(SecureStorageKey.guestId, id);
    }
  }

  Future<void> _doRefresh(String token) async {
    final response = await _http.post<dynamic>(
      ApiPath.authRefreshToken,
      data: {'refreshToken': token},
    );
    final data = response.data;
    if (data is! Map) throw StateError('Invalid refresh response');
    await saveAuth(Map<String, dynamic>.from(data));
  }

  Future<void> _persist() async {
    Future<void> write(SecureStorageKey key, String? value) {
      return value == null ? _storage.delete(key) : _storage.save(key, value);
    }

    await Future.wait([
      write(SecureStorageKey.accessToken, _accessToken),
      write(SecureStorageKey.refreshToken, _refreshToken),
      write(SecureStorageKey.userRole, _role),
      write(SecureStorageKey.userId, _userId),
      write(SecureStorageKey.tokenExpiresAt, _expiresAt?.toIso8601String()),
    ]);
  }

  @override
  void onClose() {
    _expiredController.close();
    super.onClose();
  }
}
