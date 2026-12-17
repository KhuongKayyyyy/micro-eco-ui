import 'dart:math';

/// Generates a 128-bit random key as 32 hex characters, suitable for the
/// `Idempotency-Key` header. Uses a cryptographically secure generator.
String generateIdempotencyKey() {
  final random = Random.secure();
  final buffer = StringBuffer();
  for (var i = 0; i < 16; i++) {
    buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
  }
  return buffer.toString();
}
