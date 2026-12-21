import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:sqflite/sqflite.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

/// Registers and logs in users against the local SQLite database.
///
/// Passwords are never stored as plain text: each user gets a random salt,
/// and we store sha256(salt + password). Demo only: a production app would
/// use a slow hash such as bcrypt or argon2, or a real auth server.
class AuthRepository {
  AuthRepository(this._db);

  final Database _db;

  Future<void> register(String email, String password) async {
    final salt = _newSalt();
    try {
      await _db.insert('users', {
        'email': email.toLowerCase(),
        'password_hash': _hash(password, salt),
        'salt': salt,
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AuthException('Email is already registered');
      }
      throw const AuthException('Could not create account');
    }
  }

  Future<void> login(String email, String password) async {
    final List<Map<String, Object?>> rows;
    try {
      rows = await _db.query(
        'users',
        columns: ['password_hash', 'salt'],
        where: 'email = ?',
        whereArgs: [email.toLowerCase()],
        limit: 1,
      );
    } on DatabaseException {
      throw const AuthException('Could not log in');
    }

    // Same message for "no such email" and "wrong password",
    // so nobody can probe which emails are registered.
    if (rows.isEmpty) {
      throw const AuthException('Invalid email or password');
    }
    final user = rows.first;
    if (_hash(password, user['salt'] as String) != user['password_hash']) {
      throw const AuthException('Invalid email or password');
    }
  }

  String _newSalt() {
    final random = Random.secure();
    return base64Encode(List.generate(16, (_) => random.nextInt(256)));
  }

  String _hash(String password, String salt) {
    return sha256.convert(utf8.encode('$salt$password')).toString();
  }
}
