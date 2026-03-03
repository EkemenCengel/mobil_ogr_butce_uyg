import 'package:mysql_client/mysql_client.dart';
import '../config.dart';

class Database {
  static MySQLConnection? _connection;

  static Future<MySQLConnection> getConnection() async {
    if (_connection == null || !_connection!.connected) {
      _connection = await MySQLConnection.createConnection(
        host: Config.dbHost,
        port: Config.dbPort,
        userName: Config.dbUser,
        password: Config.dbPassword,
        databaseName: Config.dbName,
      );
      await _connection!.connect();
    }
    return _connection!;
  }

  static Future<void> initialize() async {
    final conn = await getConnection();

    // Users tablosu
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        name VARCHAR(100) NOT NULL,
        email VARCHAR(255) NOT NULL UNIQUE,
        password_hash VARCHAR(255) NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Transactions tablosu
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS transactions (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        type ENUM('income', 'expense') NOT NULL,
        category VARCHAR(100) NOT NULL,
        amount DECIMAL(10, 2) NOT NULL,
        description VARCHAR(500),
        date DATE NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Budgets tablosu
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS budgets (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        month INT NOT NULL,
        year INT NOT NULL,
        total_limit DECIMAL(10, 2) NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        UNIQUE KEY unique_budget (user_id, month, year),
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    print('✅ Veritabanı tabloları başarıyla oluşturuldu.');
  }

  static Future<void> close() async {
    if (_connection != null && _connection!.connected) {
      await _connection!.close();
    }
  }
}
