/// Backend configuration constants
class Config {
  // MySQL Settings
  static const String dbHost = 'localhost';
  static const int dbPort = 3306;
  static const String dbUser = 'root';
  static const String dbPassword = '';
  static const String dbName = 'mobil_uyg_hafta_2';

  // JWT Settings
  static const String jwtSecret = 'ogrenci_butce_yoneticisi_secret_key_2026';
  static const Duration jwtExpiry = Duration(hours: 24);

  // Server Settings
  static const int serverPort = 8080;
  static const String serverHost = 'localhost';
}
