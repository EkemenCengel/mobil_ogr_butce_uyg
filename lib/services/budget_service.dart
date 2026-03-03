import '../db/database_helper.dart';
import '../models/budget.dart';
import 'auth_service.dart';

class BudgetService {
  /// Bütçe oluştur veya güncelle
  static Future<Map<String, dynamic>> createOrUpdate(int month, int year, double totalLimit) async {
    try {
      final userId = await AuthService.getUserId();
      if (userId == null) return {'success': false, 'message': 'Oturum açılmamış'};

      final db = await DatabaseHelper().database;

      // Mevcut bütçe kontrolü
      final existing = await db.query(
        'budgets',
        where: 'user_id = ? AND month = ? AND year = ?',
        whereArgs: [userId, month, year],
      );

      if (existing.isNotEmpty) {
        // Güncelle
        await db.update(
          'budgets',
          {'total_limit': totalLimit},
          where: 'user_id = ? AND month = ? AND year = ?',
          whereArgs: [userId, month, year],
        );
        return {'success': true, 'message': 'Bütçe güncellendi'};
      } else {
        // Oluştur
        await db.insert('budgets', {
          'user_id': userId,
          'month': month,
          'year': year,
          'total_limit': totalLimit,
        });
        return {'success': true, 'message': 'Bütçe oluşturuldu'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Hata: $e'};
    }
  }

  /// Aylık bütçeyi getir
  static Future<Budget?> get(int month, int year) async {
    try {
      final userId = await AuthService.getUserId();
      if (userId == null) return null;

      final db = await DatabaseHelper().database;

      final result = await db.query(
        'budgets',
        where: 'user_id = ? AND month = ? AND year = ?',
        whereArgs: [userId, month, year],
      );

      if (result.isEmpty) return null;

      final row = result.first;
      final totalLimit = (row['total_limit'] as num).toDouble();

      // Toplam harcamayı hesapla
      final monthStr = month.toString().padLeft(2, '0');
      final expenseResult = await db.rawQuery(
        'SELECT COALESCE(SUM(amount), 0) as total FROM transactions WHERE user_id = ? AND type = ? AND substr(date, 1, 7) = ?',
        [userId, 'expense', '$year-$monthStr'],
      );

      final totalExpense = (expenseResult.first['total'] as num?)?.toDouble() ?? 0.0;
      final percentage = totalLimit > 0 ? (totalExpense / totalLimit * 100) : 0.0;

      String? warning;
      if (percentage >= 100) {
        warning = 'Limit aşıldı! Bütçenizi %${percentage.toStringAsFixed(1)} kullandınız.';
      } else if (percentage >= 80) {
        warning = 'Dikkat! Bütçenizin %${percentage.toStringAsFixed(1)}\'ini kullandınız.';
      }

      return Budget(
        id: row['id'] as int,
        month: row['month'] as int,
        year: row['year'] as int,
        totalLimit: totalLimit,
        totalExpense: totalExpense,
        percentage: percentage,
        warning: warning,
      );
    } catch (e) {
      return null;
    }
  }
}
