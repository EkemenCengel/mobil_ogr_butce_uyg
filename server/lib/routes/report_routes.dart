import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../db/database.dart';
import '../middleware/auth_middleware.dart';

class ReportRoutes {
  Router get router {
    final router = Router();
    router.get('/monthly-summary', _monthlySummary);
    return router;
  }

  /// GET /api/report/monthly-summary?month=X&year=Y
  Future<Response> _monthlySummary(Request request) async {
    try {
      final userId = getUserId(request);
      final queryParams = request.url.queryParameters;
      final month = queryParams['month'] ?? DateTime.now().month.toString();
      final year = queryParams['year'] ?? DateTime.now().year.toString();

      final conn = await Database.getConnection();

      // Toplam gelir
      final incomeResult = await conn.execute(
        'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE user_id = :user_id AND type = "income" AND MONTH(date) = :month AND YEAR(date) = :year',
        {'user_id': userId.toString(), 'month': month, 'year': year},
      );
      final totalIncome = double.parse(incomeResult.rows.first.colByName('total') ?? '0');

      // Toplam gider
      final expenseResult = await conn.execute(
        'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE user_id = :user_id AND type = "expense" AND MONTH(date) = :month AND YEAR(date) = :year',
        {'user_id': userId.toString(), 'month': month, 'year': year},
      );
      final totalExpense = double.parse(expenseResult.rows.first.colByName('total') ?? '0');

      // Net durum
      final net = totalIncome - totalExpense;

      // Kategori bazlı gider toplamları
      final categoryResult = await conn.execute(
        'SELECT category, SUM(amount) as total FROM transactions WHERE user_id = :user_id AND type = "expense" AND MONTH(date) = :month AND YEAR(date) = :year GROUP BY category ORDER BY total DESC',
        {'user_id': userId.toString(), 'month': month, 'year': year},
      );

      final categoryTotals = <Map<String, dynamic>>[];
      for (final row in categoryResult.rows) {
        final catTotal = double.parse(row.colByName('total')!);
        categoryTotals.add({
          'category': row.colByName('category'),
          'total': catTotal,
          'percentage': totalExpense > 0 ? (catTotal / totalExpense * 100) : 0.0,
        });
      }

      // Kategori bazlı gelir toplamları
      final incomeCategoryResult = await conn.execute(
        'SELECT category, SUM(amount) as total FROM transactions WHERE user_id = :user_id AND type = "income" AND MONTH(date) = :month AND YEAR(date) = :year GROUP BY category ORDER BY total DESC',
        {'user_id': userId.toString(), 'month': month, 'year': year},
      );

      final incomeCategoryTotals = <Map<String, dynamic>>[];
      for (final row in incomeCategoryResult.rows) {
        final catTotal = double.parse(row.colByName('total')!);
        incomeCategoryTotals.add({
          'category': row.colByName('category'),
          'total': catTotal,
          'percentage': totalIncome > 0 ? (catTotal / totalIncome * 100) : 0.0,
        });
      }

      // İşlem sayıları
      final countResult = await conn.execute(
        'SELECT COUNT(*) as count FROM transactions WHERE user_id = :user_id AND MONTH(date) = :month AND YEAR(date) = :year',
        {'user_id': userId.toString(), 'month': month, 'year': year},
      );
      final transactionCount = int.parse(countResult.rows.first.colByName('count') ?? '0');

      return Response.ok(
        jsonEncode({
          'summary': {
            'month': int.parse(month),
            'year': int.parse(year),
            'totalIncome': totalIncome,
            'totalExpense': totalExpense,
            'net': net,
            'transactionCount': transactionCount,
            'expenseCategoryTotals': categoryTotals,
            'incomeCategoryTotals': incomeCategoryTotals,
          }
        }),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      print('Monthly summary error: $e');
      return Response.internalServerError(
        body: jsonEncode({'error': 'Sunucu hatası: $e'}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }
}
