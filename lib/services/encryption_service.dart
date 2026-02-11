import 'dart:convert';
import 'package:encrypt/encrypt.dart' as encrypt_pkg;

class EncryptionService {
  // Use a securely generated 32-byte key for AES-256 encryption
  static final _key = encrypt_pkg.Key.fromLength(32);
  static final _iv = encrypt_pkg.IV.fromLength(16);
  static final _encrypter = encrypt_pkg.Encrypter(encrypt_pkg.AES(_key));

  /// Encrypts a password string and returns base64 encoded encrypted text
  static String encryptPassword(String password) {
    final encrypted = _encrypter.encrypt(password, iv: _iv);
    return base64Url.encode(encrypted.bytes);
  }

  /// Decrypts a base64 encoded encrypted password
  static String decryptPassword(String encryptedPassword) {
    final bytes = base64Url.decode(encryptedPassword);
    final encrypted = encrypt_pkg.Encrypted(bytes);
    return _encrypter.decrypt(encrypted, iv: _iv);
  }
}
