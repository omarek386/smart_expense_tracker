import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  static const String _usersBoxName = 'registered_users_box';
  static const String _sessionKey = 'active_user_session_email';

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  @override
  Future<UserEntity?> login(String email, String password) async {
    final box = await Hive.openBox(_usersBoxName);
    final normalizedEmail = email.trim().toLowerCase();
    final userJsonStr = box.get(normalizedEmail);

    if (userJsonStr == null) return null;

    final userMap = Map<String, dynamic>.from(
      jsonDecode(userJsonStr as String),
    );
    final user = UserEntity.fromJson(userMap);
    final hashedPassword = _hashPassword(password);

    if (user.passwordHash == hashedPassword) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, normalizedEmail);
      return user;
    }

    return null;
  }

  @override
  Future<bool> register(String email, String password, String name) async {
    final box = await Hive.openBox(_usersBoxName);
    final normalizedEmail = email.trim().toLowerCase();

    if (box.containsKey(normalizedEmail)) {
      return false; // User already exists
    }

    final user = UserEntity(
      email: normalizedEmail,
      passwordHash: _hashPassword(password),
      name: name.trim(),
    );

    await box.put(normalizedEmail, jsonEncode(user.toJson()));

    // Automatically log in on registration
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, normalizedEmail);

    return true;
  }

  @override
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final activeEmail = prefs.getString(_sessionKey);

    if (activeEmail == null) return null;

    final box = await Hive.openBox(_usersBoxName);
    final userJsonStr = box.get(activeEmail);
    if (userJsonStr == null) return null;

    final userMap = Map<String, dynamic>.from(
      jsonDecode(userJsonStr as String),
    );
    return UserEntity.fromJson(userMap);
  }
}
