import 'package:ecommerce_app/constants/app_routes.dart';
import 'package:ecommerce_app/data/auth/auth_session.dart';
import 'package:get/get.dart';

/// Returns true when the user is signed in. Otherwise opens the sign-in
/// screen (flagged with `fromGuard`) and returns true only if the user ends
/// up signed in when it closes.
Future<bool> requireLogin() async {
  final session = Get.find<AuthSession>();
  if (session.isLoggedIn) return true;
  await Get.toNamed(AppRoutes.signIn, arguments: {'fromGuard': true});
  return session.isLoggedIn;
}

/// True when the current auth route was opened by [requireLogin].
bool isOpenedFromGuard() {
  final args = Get.arguments;
  return args is Map && args['fromGuard'] == true;
}

/// Leaves the auth flow after a successful sign-in or sign-up: back to the
/// screen that asked for login, or to the tabs otherwise.
void completeAuthFlow({required bool fromGuard}) {
  if (fromGuard) {
    Get.until(
      (route) =>
          route.settings.name != AppRoutes.signIn &&
          route.settings.name != AppRoutes.signUp,
    );
  } else {
    Get.offAllNamed(AppRoutes.tabScreen);
  }
}
