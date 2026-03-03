import '../db/database_helper.dart';
import '../models/transaction.dart';
import 'auth_service.dart';

class TransactionService {
  /// Yeni işlem ekle
  static Future<Map<String, dynamic>> create(Transaction transaction) async {
    try {
      final userId = await AuthService.getUserId();
      if (userId == null) return {'success': false, 'message': 'Oturum açılmamış'};

      final db = await DatabaseHelper().database;
      final id = await db.insert('transactions', {
        'user_id': userId,
        'type': transaction.type,
        'category': transaction.category,
        'amount': transaction.amount,
        'description': transaction.description,
        'date': transaction.date,
      });

      return {'success': true, 'message': 'İşlem başarıyla eklendi', 'id': id};
    } catch (e) {
      return {'success': false, 'message': 'Hata: $e'};
    }
  }

  /// İşlemleri listele
  static Future<List<Transaction>> list({
    String? category,
    String? type,
    int? month,
    int? year,
  }) async {
    try {
      final userId = await AuthService.getUserId();
      if (userId == null) return [];

      final db = await DatabaseHelper().database;

      String where = 'user_id = ?';
      List<dynamic> whereArgs = [userId];

      if (category != null && category.isNotEmpty) {
        where += ' AND category = ?';
        whereArgs.add(category);
      }
      if (type != null && type.isNotEmpty) {
        where += ' AND type = ?';
        whereArgs.add(type);
      }
      if (month != null && year != null) {
        // SQLite tarih filtreleme: date formatı yyyy-MM-dd
        final monthStr = month.toString().padLeft(2, '0');
        where += ' AND substr(date, 1, 7) = ?';
        whereArgs.add('$year-$monthStr');
      }

      final result = await db.query(
        'transactions',
        where: where,
        whereArgs: whereArgs,
        orderBy: 'date DESC',
      );

      return result.map((row) => Transaction.fromJson({
        'id': row['id'],
        'user_id': row['user_id'],
        'type': row['type'],
        'category': row['category'],
        'amount': row['amount'],
        'description': row['description'],
        'date': row['date'],
      })).toList();
    } catch (e) {
      return [];
    }
  }

  /// İşlem güncelle
  static Future<Map<String, dynamic>> update(int id, Transaction transaction) async {
    try {
      final userId = await AuthService.getUserId();
      if (userId == null) return {'success': false, 'message': 'Oturum açılmamış'};

      final db = await DatabaseHelper().database;
      final count = await db.update(
        'transactions',
        {
          'type': transaction.type,
          'category': transaction.category,
          'amount': transaction.amount,
          'description': transaction.description,
          'date': transaction.date,
        },
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, userId],
      );

      if (count == 0) return {'success': false, 'message': 'İşlem bulunamadı'};
      return {'success': true, 'message': 'İşlem güncellendi'};
    } catch (e) {
      return {'success': false, 'message': 'Hata: $e'};
    }
  }

  /// İşlem sil
  static Future<Map<String, dynamic>> delete(int id) async {
    try {
      final userId = await AuthService.getUserId();
      if (userId == null) return {'success': false, 'message': 'Oturum açılmamış'};

      final db = await DatabaseHelper().database;
      final count = await db.delete(
        'transactions',
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, userId],
      );

      if (count == 0) return {'success': false, 'message': 'İşlem bulunamadı'};
      return {'success': true, 'message': 'İşlem silindi'};
    } catch (e) {
      return {'success': false, 'message': 'Hata: $e'};
    }
  }
}
