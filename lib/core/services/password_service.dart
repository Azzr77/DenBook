import 'dart:convert';

import 'package:crypto/crypto.dart';

class PasswordService {
  PasswordService._();

  /// Converts a plain password into a SHA-256 hash.
  static String hash(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  /// Verifies a password against its stored hash.
  static bool verify({
    required String password,
    required String passwordHash,
  }) {
    return hash(password) == passwordHash;
  }
}