import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db/database.dart';
import '../middleware/auth_middleware.dart';

class BudgetRoutes {
  Router get router {
    final router = Router();

    router.post('/', _createOrUpdate);
    router.get('/<month>/<year>', _get);
    router.put('/<id>', _update);

    return router;
  }

  /// POST /api/budget — Bütçe oluştur veya güncelle
  Future<Response> _createOrUpdate(Request request) async {
    try {
      final userId = getUserId(request);
      final body = jsonDecode(await request.readAsString());

      final month = body['month'] as int?;
      final year = body['year'] as int?;
      final totalLimit = body['total_limit'];

      if (month == null || year == null || totalLimit == null) {
        return Response(400,
          body: jsonEncode({'error': 'Ay, yıl ve limit değeri gereklidir'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final conn = await Database.getConnection();

      // Mevcut bütçe kontrolü
      final existing = await conn.execute(
        'SELECT id FROM budgets WHERE user_id = :user_id AND month = :month AND year = :year',
        {'user_id': userId.toString(), 'month': month.toString(), 'year': year.toString()},
      );

      if (existing.rows.isNotEmpty) {
        // Güncelle
        await conn.execute(
          'UPDATE budgets SET total_limit = :total_limit WHERE user_id = :user_id AND month = :month AND year = :year',
          {
            'total_limit': totalLimit.toString(),
            'user_id': userId.toString(),
            'month': month.toString(),
            'year': year.toString(),
          },
        );
        return Response.ok(
          jsonEncode({'message': 'Bütçe güncellendi'}),
          headers: {'Content-Type': 'application/json'},
        );
      } else {
        // Oluştur
        final result = await conn.execute(
          'INSERT INTO budgets (user_id, month, year, total_limit) VALUES (:user_id, :month, :year, :total_limit)',
          {
            'user_id': userId.toString(),
            'month': month.toString(),
            'year': year.toString(),
            'total_limit': totalLimit.toString(),
          },
        );
        return Response.ok(
          jsonEncode({
            'message': 'Bütçe oluşturuldu',
            'id': result.lastInsertID.toInt(),
          }),
          headers: {'Content-Type': 'application/json'},
        );
      }
    } catch (e) {
      return Response.internalServerError(
        body: jsonEncode({'error': 'Sunucu hatası: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  /// GET /api/budget/<month>/<year> — Aylık bütçeyi getir
  Future<Response> _get(Request request, String month, String year) async {
    try {
      final userId = getUserId(request);
      final conn = await Database.getConnection();

      final result = await conn.execute(
        'SELECT * FROM budgets WHERE user_id = :user_id AND month = :month AND year = :year',
        {'user_id': userId.toString(), 'month': month, 'year': year},
      );

      if (result.rows.isEmpty) {
        return Response.ok(
          jsonEncode({'budget': null}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final row = result.rows.first;

      // Toplam harcamayı hesapla
      final expenseResult = await conn.execute(
        'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE user_id = :user_id AND type = "expense" AND MONTH(date) = :month AND YEAR(date) = :year',
        {'user_id': userId.toString(), 'month': month, 'year': year},
      );

      final totalExpense = double.parse(expenseResult.rows.first.colByName('total') ?? '0');
      final totalLimit = double.parse(row.colByName('total_limit')!);
      final percentage = totalLimit > 0 ? (totalExpense / totalLimit * 100) : 0.0;

      String? warning;
      if (percentage >= 100) {
        warning = 'Limit aşıldı! Bütçenizi %${percentage.toStringAsFixed(1)} kullandınız.';
      } else if (percentage >= 80) {
        warning = 'Dikkat! Bütçenizin %${percentage.toStringAsFixed(1)}\'ini kullandınız.';
      }

      return Response.ok(
        jsonEncode({
          'budget': {
            'id': int.parse(row.colByName('id')!),
            'month': int.parse(row.colByName('month')!),
            'year': int.parse(row.colByName('year')!),
            'total_limit': totalLimit,
            'total_expense': totalExpense,
            'percentage': percentage,
            'warning': warning,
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

  /// PUT /api/budget/<id> — Bütçe güncelle
  Future<Response> _update(Request request, String id) async {
    try {
      final userId = getUserId(request);
      final body = jsonDecode(await request.readAsString());
      final totalLimit = body['total_limit'];

      if (totalLimit == null) {
        return Response(400,
          body: jsonEncode({'error': 'Limit değeri gereklidir'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      final conn = await Database.getConnection();
      final result = await conn.execute(
        'UPDATE budgets SET total_limit = :total_limit WHERE id = :id AND user_id = :user_id',
        {
          'total_limit': totalLimit.toString(),
          'id': id,
          'user_id': userId.toString(),
        },
      );

      if (result.affectedRows.toInt() == 0) {
        return Response.notFound(
          jsonEncode({'error': 'Bütçe bulunamadı'}),
          headers: {'Content-Type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({'message': 'Bütçe güncellendi'}),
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
