import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:dbcrypt/dbcrypt.dart';
import '../db/database.dart';
import '../config.dart';

class AuthRoutes {
  Router get router {
    final router = Router();

    // POST /api/auth/register
    router.post('/register', _register);

    // POST /api/auth/login
    router.post('/login', _login);

    // GET /api/auth/me (korumalı — middleware server.dart'ta uygulanır)
    router.get('/me', _me);

    return router;
  }

  Future<Response> _register(Request request) async {
    try {
      final body = jsonDecode(await request.readAsString());
      final name = body['name'] as String?;
      final email = body['email'] as String?;
      final password = body['password'] as String?;

      if (name == null || email == null || password == null) {
        return Response(400,
          body: jsonEncode({'error': 'Ad, e-posta ve şifre gereklidir'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final conn = await Database.getConnection();

      // E-posta kontrolü
      final existing = await conn.execute(
        'SELECT id FROM users WHERE email = :email',
        {'email': email},
      );
      if (existing.rows.isNotEmpty) {
        return Response(409,
          body: jsonEncode({'error': 'Bu e-posta adresi zaten kayıtlı'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      // Şifreyi hashle
      final hashedPassword = DBCrypt().hashpw(password, DBCrypt().gensalt());

      // Kullanıcı oluştur
      final result = await conn.execute(
        'INSERT INTO users (name, email, password_hash) VALUES (:name, :email, :password_hash)',
        {'name': name, 'email': email, 'password_hash': hashedPassword},
      );

      final userId = result.lastInsertID.toInt();

      // JWT oluştur
      final jwt = JWT({'userId': userId, 'email': email});
      final token = jwt.sign(
        SecretKey(Config.jwtSecret),
        expiresIn: Config.jwtExpiry,
      );

      return Response.ok(
        jsonEncode({
          'message': 'Kayıt başarılı',
          'token': token,
          'user': {'id': userId, 'name': name, 'email': email},
        }),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      print('Register error: $e');
      return Response.internalServerError(
        body: jsonEncode({'error': 'Sunucu hatası: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  Future<Response> _login(Request request) async {
    try {
      final body = jsonDecode(await request.readAsString());
      final email = body['email'] as String?;
      final password = body['password'] as String?;

      if (email == null || password == null) {
        return Response(400,
          body: jsonEncode({'error': 'E-posta ve şifre gereklidir'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final conn = await Database.getConnection();
      final result = await conn.execute(
        'SELECT id, name, email, password_hash FROM users WHERE email = :email',
        {'email': email},
      );

      if (result.rows.isEmpty) {
        return Response(401,
          body: jsonEncode({'error': 'Geçersiz e-posta veya şifre'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final row = result.rows.first;
      final storedHash = row.colByName('password_hash')!;

      if (!DBCrypt().checkpw(password, storedHash)) {
        return Response(401,
          body: jsonEncode({'error': 'Geçersiz e-posta veya şifre'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final userId = int.parse(row.colByName('id')!);
      final userName = row.colByName('name')!;

      // JWT oluştur
      final jwt = JWT({'userId': userId, 'email': email});
      final token = jwt.sign(
        SecretKey(Config.jwtSecret),
        expiresIn: Config.jwtExpiry,
      );

      return Response.ok(
        jsonEncode({
          'message': 'Giriş başarılı',
          'token': token,
          'user': {'id': userId, 'name': userName, 'email': email},
        }),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      print('Login error: $e');
      return Response.internalServerError(
        body: jsonEncode({'error': 'Sunucu hatası: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  Future<Response> _me(Request request) async {
    try {
      final userId = int.parse(request.headers['X-User-Id']!);
      final conn = await Database.getConnection();

      final result = await conn.execute(
        'SELECT id, name, email, created_at FROM users WHERE id = :id',
        {'id': userId.toString()},
      );

      if (result.rows.isEmpty) {
        return Response.notFound(
          jsonEncode({'error': 'Kullanıcı bulunamadı'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final row = result.rows.first;
      return Response.ok(
        jsonEncode({
          'user': {
            'id': int.parse(row.colByName('id')!),
            'name': row.colByName('name'),
            'email': row.colByName('email'),
            'created_at': row.colByName('created_at'),
          }
        }),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': 'Sunucu hatası: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }
}
