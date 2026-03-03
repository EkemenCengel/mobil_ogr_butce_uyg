import '../db/database_helper.dart';
import 'auth_service.dart';

class ReportService {
  /// Aylık rapor özeti
  static Future<Map<String, dynamic>?> getMonthlySummary(int month, int year) async {
    try {
      final userId = await AuthService.getUserId();
      if (userId == null) return null;

      final db = await DatabaseHelper().database;
      final monthStr = month.toString().padLeft(2, '0');
      final datePrefix = '$year-$monthStr';

      // Toplam gelir
      final incomeResult = await db.rawQuery(
        'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE user_id = ? AND type = ? AND substr(date, 1, 7) = ?',
        [userId, 'income', datePrefix],
      );
      final totalIncome = (incomeResult.first['total'] as num?)?.toDouble() ?? 0.0;

      // Toplam gider
      final expenseResult = await db.rawQuery(
        'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE user_id = ? AND type = ? AND substr(date, 1, 7) = ?',
        [userId, 'expense', datePrefix],
      );
      final totalExpense = (expenseResult.first['total'] as num?)?.toDouble() ?? 0.0;

      // Net durum
      final net = totalIncome - totalExpense;

      // Kategori bazlı gider toplamları
      final expenseCategoryResult = await db.rawQuery(
        'SELECT category, SUM(amount) as total FROM transactions WHERE user_id = ? AND type = ? AND substr(date, 1, 7) = ? GROUP BY category ORDER BY total DESC',
        [userId, 'expense', datePrefix],
      );

      final expenseCategoryTotals = expenseCategoryResult.map((row) {
        final catTotal = (row['total'] as num?)?.toDouble() ?? 0.0;
        return {
          'category': row['category'],
          'total': catTotal,
          'percentage': totalExpense > 0 ? (catTotal / totalExpense * 100) : 0.0,
        };
      }).toList();

      // Kategori bazlı gelir toplamları
      final incomeCategoryResult = await db.rawQuery(
        'SELECT category, SUM(amount) as total FROM transactions WHERE user_id = ? AND type = ? AND substr(date, 1, 7) = ? GROUP BY category ORDER BY total DESC',
        [userId, 'income', datePrefix],
      );

      final incomeCategoryTotals = incomeCategoryResult.map((row) {
        final catTotal = (row['total'] as num?)?.toDouble() ?? 0.0;
        return {
          'category': row['category'],
          'total': catTotal,
          'percentage': totalIncome > 0 ? (catTotal / totalIncome * 100) : 0.0,
        };
      }).toList();

      // İşlem sayısı
      final countResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM transactions WHERE user_id = ? AND substr(date, 1, 7) = ?',
        [userId, datePrefix],
      );
      final transactionCount = (countResult.first['count'] as int?) ?? 0;

      return {
        'month': month,
        'year': year,
        'totalIncome': totalIncome,
        'totalExpense': totalExpense,
        'net': net,
        'transactionCount': transactionCount,
        'expenseCategoryTotals': expenseCategoryTotals,
        'incomeCategoryTotals': incomeCategoryTotals,
      };
    } catch (e) {
      return null;
    }
  }
}
