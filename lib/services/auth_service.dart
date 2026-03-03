import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';
import '../models/user.dart';

class AuthService {
  static const String _userIdKey = 'auth_user_id';
  static const String _userKey = 'auth_user';

  /// Şifreyi hashle (SHA-256)
  static String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Kullanıcı ID'sini kaydet
  static Future<void> _saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, userId);
  }

  /// Kullanıcı ID'sini getir
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  /// Kullanıcı bilgisini kaydet
  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  /// Kullanıcı bilgisini getir
  static Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString(_userKey);
    if (userStr != null) {
      return User.fromJson(jsonDecode(userStr));
    }
    return null;
  }

  /// Oturum açık mı?
  static Future<bool> isLoggedIn() async {
    final userId = await getUserId();
    return userId != null;
  }

  /// Çıkış yap
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_userKey);
  }

  /// Kayıt ol
  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final db = await DatabaseHelper().database;

      // E-posta kontrolü
      final existing = await db.query('users', where: 'email = ?', whereArgs: [email]);
      if (existing.isNotEmpty) {
        return {'success': false, 'message': 'Bu e-posta adresi zaten kayıtlı'};
      }

      // Şifreyi hashle ve kullanıcı oluştur
      final hashedPassword = _hashPassword(password);
      final userId = await db.insert('users', {
        'name': name,
        'email': email,
        'password_hash': hashedPassword,
      });

      final user = User(id: userId, name: name, email: email);
      await _saveUserId(userId);
      await saveUser(user);

      return {'success': true, 'message': 'Kayıt başarılı'};
    } catch (e) {
      return {'success': false, 'message': 'Hata: $e'};
    }
  }

  /// Giriş yap
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final db = await DatabaseHelper().database;

      final result = await db.query('users', where: 'email = ?', whereArgs: [email]);

      if (result.isEmpty) {
        return {'success': false, 'message': 'Geçersiz e-posta veya şifre'};
      }

      final row = result.first;
      final storedHash = row['password_hash'] as String;
      final inputHash = _hashPassword(password);

      if (storedHash != inputHash) {
        return {'success': false, 'message': 'Geçersiz e-posta veya şifre'};
      }

      final userId = row['id'] as int;
      final userName = row['name'] as String;

      final user = User(id: userId, name: userName, email: email);
      await _saveUserId(userId);
      await saveUser(user);

      return {'success': true, 'message': 'Giriş başarılı'};
    } catch (e) {
      return {'success': false, 'message': 'Hata: $e'};
    }
  }
}
