import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db/database.dart';
import '../middleware/auth_middleware.dart';

class TransactionRoutes {
  Router get router {
    final router = Router();

    // Tüm endpointler korumalı (middleware server.dart'ta)
    router.post('/', _create);
    router.get('/', _list);
    router.put('/<id>', _update);
    router.delete('/<id>', _delete);

    return router;
  }

  /// POST /api/transactions — Yeni işlem ekle
  Future<Response> _create(Request request) async {
    try {
      final userId = getUserId(request);
      final body = jsonDecode(await request.readAsString());

      final type = body['type'] as String?;
      final category = body['category'] as String?;
      final amount = body['amount'];
      final description = body['description'] as String? ?? '';
      final date = body['date'] as String?;

      if (type == null || category == null || amount == null || date == null) {
        return Response(400,
          body: jsonEncode({'error': 'Tür, kategori, tutar ve tarih gereklidir'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      if (type != 'income' && type != 'expense') {
        return Response(400,
          body: jsonEncode({'error': 'Tür "income" veya "expense" olmalıdır'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final conn = await Database.getConnection();
      final result = await conn.execute(
        'INSERT INTO transactions (user_id, type, category, amount, description, date) VALUES (:user_id, :type, :category, :amount, :description, :date)',
        {
          'user_id': userId.toString(),
          'type': type,
          'category': category,
          'amount': amount.toString(),
          'description': description,
          'date': date,
        },
      );

      return Response.ok(
        jsonEncode({
          'message': 'İşlem başarıyla eklendi',
          'id': result.lastInsertID.toInt(),
        }),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      print('Create transaction error: $e');
      return Response.internalServerError(
        body: jsonEncode({'error': 'Sunucu hatası: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  /// GET /api/transactions — İşlemleri listele
  Future<Response> _list(Request request) async {
    try {
      final userId = getUserId(request);
      final conn = await Database.getConnection();

      // Opsiyonel filtreler
      final queryParams = request.url.queryParameters;
      final category = queryParams['category'];
      final month = queryParams['month'];
      final year = queryParams['year'];
      final type = queryParams['type'];

      String query = 'SELECT * FROM transactions WHERE user_id = :user_id';
      final params = <String, String>{'user_id': userId.toString()};

      if (category != null && category.isNotEmpty) {
        query += ' AND category = :category';
        params['category'] = category;
      }
      if (type != null && type.isNotEmpty) {
        query += ' AND type = :type';
        params['type'] = type;
      }
      if (month != null && year != null) {
        query += ' AND MONTH(date) = :month AND YEAR(date) = :year';
        params['month'] = month;
        params['year'] = year;
      }

      query += ' ORDER BY date DESC';

      final result = await conn.execute(query, params);

      final transactions = result.rows.map((row) => {
        'id': int.parse(row.colByName('id')!),
        'user_id': int.parse(row.colByName('user_id')!),
        'type': row.colByName('type'),
        'category': row.colByName('category'),
        'amount': double.parse(row.colByName('amount')!),
        'description': row.colByName('description'),
        'date': row.colByName('date'),
      }).toList();

      return Response.ok(
        jsonEncode({'transactions': transactions}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      print('List transactions error: $e');
      return Response.internalServerError(
        body: jsonEncode({'error': 'Sunucu hatası: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  /// PUT /api/transactions/<id> — İşlemi güncelle
  Future<Response> _update(Request request, String id) async {
    try {
      final userId = getUserId(request);
      final body = jsonDecode(await request.readAsString());

      final conn = await Database.getConnection();

      // Ownership kontrolü
      final existing = await conn.execute(
        'SELECT id FROM transactions WHERE id = :id AND user_id = :user_id',
        {'id': id, 'user_id': userId.toString()},
      );
      if (existing.rows.isEmpty) {
        return Response.notFound(
          jsonEncode({'error': 'İşlem bulunamadı'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final type = body['type'] as String?;
      final category = body['category'] as String?;
      final amount = body['amount'];
      final description = body['description'] as String?;
      final date = body['date'] as String?;

      await conn.execute(
        'UPDATE transactions SET type = :type, category = :category, amount = :amount, description = :description, date = :date WHERE id = :id AND user_id = :user_id',
        {
          'type': type ?? '',
          'category': category ?? '',
          'amount': amount?.toString() ?? '0',
          'description': description ?? '',
          'date': date ?? '',
          'id': id,
          'user_id': userId.toString(),
        },
      );

      return Response.ok(
        jsonEncode({'message': 'İşlem güncellendi'}),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': 'Sunucu hatası: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  /// DELETE /api/transactions/<id> — İşlemi sil
  Future<Response> _delete(Request request, String id) async {
    try {
      final userId = getUserId(request);
      final conn = await Database.getConnection();

      final result = await conn.execute(
        'DELETE FROM transactions WHERE id = :id AND user_id = :user_id',
        {'id': id, 'user_id': userId.toString()},
      );

      if (result.affectedRows.toInt() == 0) {
        return Response.notFound(
          jsonEncode({'error': 'İşlem bulunamadı'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({'message': 'İşlem silindi'}),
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
