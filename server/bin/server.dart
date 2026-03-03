import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_cors_headers/shelf_cors_headers.dart';

import 'package:ogrenci_butce_server/config.dart';
import 'package:ogrenci_butce_server/db/database.dart';
import 'package:ogrenci_butce_server/middleware/auth_middleware.dart';
import 'package:ogrenci_butce_server/routes/auth_routes.dart';
import 'package:ogrenci_butce_server/routes/transaction_routes.dart';
import 'package:ogrenci_butce_server/routes/budget_routes.dart';
import 'package:ogrenci_butce_server/routes/report_routes.dart';

void main() async {
  // Veritabanı bağlantısı ve tablo oluşturma
  print('🔌 MySQL veritabanına bağlanılıyor...');
  await Database.initialize();

  // Route'lar
  final authRoutes = AuthRoutes();
  final transactionRoutes = TransactionRoutes();
  final budgetRoutes = BudgetRoutes();
  final reportRoutes = ReportRoutes();

  // Ana router
  final app = Router();

  // Auth route'ları (register ve login korumasız)
  app.mount('/api/auth/', authRoutes.router.call);

  // Korumalı route'lar — auth middleware ile sarmalanır
  final protectedTransactions = const Pipeline()
      .addMiddleware(authMiddleware())
      .addHandler(transactionRoutes.router.call);
  app.mount('/api/transactions/', protectedTransactions);

  final protectedBudget = const Pipeline()
      .addMiddleware(authMiddleware())
      .addHandler(budgetRoutes.router.call);
  app.mount('/api/budget/', protectedBudget);

  final protectedReport = const Pipeline()
      .addMiddleware(authMiddleware())
      .addHandler(reportRoutes.router.call);
  app.mount('/api/report/', protectedReport);

  // /api/auth/me endpointini de korumalı yap
  // (AuthRoutes'ta me handler var, ama middleware burada uygulanıyor)

  // CORS ve logging middleware
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(corsHeaders(
        headers: {
          ACCESS_CONTROL_ALLOW_ORIGIN: '*',
          ACCESS_CONTROL_ALLOW_METHODS: 'GET, POST, PUT, DELETE, OPTIONS',
          ACCESS_CONTROL_ALLOW_HEADERS: 'Origin, Content-Type, Authorization',
        },
      ))
      .addHandler(app.call);

  // Server başlat
  final server = await shelf_io.serve(
    handler,
    InternetAddress.anyIPv4,
    Config.serverPort,
  );

  print('');
  print('🚀 Öğrenci Bütçe Yöneticisi API Sunucusu başlatıldı!');
  print('📡 http://${Config.serverHost}:${server.port}');
  print('');
  print('API Endpointleri:');
  print('  POST   /api/auth/register');
  print('  POST   /api/auth/login');
  print('  GET    /api/auth/me');
  print('  POST   /api/transactions');
  print('  GET    /api/transactions');
  print('  PUT    /api/transactions/{id}');
  print('  DELETE /api/transactions/{id}');
  print('  POST   /api/budget');
  print('  GET    /api/budget/{month}/{year}');
  print('  PUT    /api/budget/{id}');
  print('  GET    /api/report/monthly-summary');
  print('');
}
