import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import '../config.dart';

/// JWT authentication middleware
Middleware authMiddleware() {
  return (Handler innerHandler) {
    return (Request request) {
      final authHeader = request.headers['Authorization'];
      if (authHeader == null || !authHeader.startsWith('Bearer ')) {
        return Response.forbidden(
          jsonEncode({'error': 'Yetkilendirme gerekli'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final token = authHeader.substring(7);
      try {
        final jwt = JWT.verify(token, SecretKey(Config.jwtSecret));
        final payload = jwt.payload as Map<String, dynamic>;
        final userId = payload['userId'];

        // userId'yi request context'e ekle
        final updatedRequest = request.change(
          headers: {...request.headers, 'X-User-Id': userId.toString()},
        );
        return innerHandler(updatedRequest);
      } catch (e) {
        return Response.forbidden(
          jsonEncode({'error': 'Geçersiz token'}),
          headers: {'Content-Type': 'application/json'},
        );
      }
    };
  };
}

/// Extracts user ID from the request headers (set by auth middleware)
int getUserId(Request request) {
  return int.parse(request.headers['X-User-Id']!);
}
