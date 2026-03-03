import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Ana renkler
  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF5A52D5);
  static const Color primaryLight = Color(0xFF8B83FF);
  static const Color accentColor = Color(0xFF00D4AA);
  static const Color warningColor = Color(0xFFFFB74D);
  static const Color dangerColor = Color(0xFFFF5252);
  static const Color successColor = Color(0xFF4CAF50);

  // Arka plan renkleri
  static const Color scaffoldBg = Color(0xFFF5F7FA);
  static const Color cardBg = Colors.white;
  static const Color darkBg = Color(0xFF1A1A2E);
  static const Color darkCard = Color(0xFF16213E);

  // Metin renkleri
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textLight = Color(0xFFB2BEC3);

  // Gelir / Gider renkleri
  static const Color incomeColor = Color(0xFF00B894);
  static const Color expenseColor = Color(0xFFE17055);

  // Kategori renkleri
  static final Map<String, Color> categoryColors = {
    'Yemek': const Color(0xFFFF6B6B),
    'Ulaşım': const Color(0xFF4ECDC4),
    'Eğitim': const Color(0xFF45B7D1),
    'Eğlence': const Color(0xFFF9CA24),
    'Sağlık': const Color(0xFF6C5CE7),
    'Giyim': const Color(0xFFE056A0),
    'Kira': const Color(0xFFFF9F43),
    'Faturalar': const Color(0xFF00CEC9),
    'Burs': const Color(0xFF26DE81),
    'Maaş': const Color(0xFF2ED573),
    'Aile Desteği': const Color(0xFF1DD1A1),
    'Diğer': const Color(0xFF636E72),
  };

  static Color getCategoryColor(String category) {
    return categoryColors[category] ?? const Color(0xFF636E72);
  }

  // Kategori ikonları
  static final Map<String, IconData> categoryIcons = {
    'Yemek': Icons.restaurant,
    'Ulaşım': Icons.directions_bus,
    'Eğitim': Icons.school,
    'Eğlence': Icons.movie,
    'Sağlık': Icons.local_hospital,
    'Giyim': Icons.checkroom,
    'Kira': Icons.home,
    'Faturalar': Icons.receipt_long,
    'Burs': Icons.account_balance,
    'Maaş': Icons.work,
    'Aile Desteği': Icons.family_restroom,
    'Diğer': Icons.more_horiz,
  };

  static IconData getCategoryIcon(String category) {
    return categoryIcons[category] ?? Icons.category;
  }

  // Gider kategorileri
  static const List<String> expenseCategories = [
    'Yemek',
    'Ulaşım',
    'Eğitim',
    'Eğlence',
    'Sağlık',
    'Giyim',
    'Kira',
    'Faturalar',
    'Diğer',
  ];

  // Gelir kategorileri
  static const List<String> incomeCategories = [
    'Burs',
    'Maaş',
    'Aile Desteği',
    'Diğer',
  ];

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: accentColor,
        surface: cardBg,
        error: dangerColor,
      ),
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: GoogleFonts.interTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: cardBg,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: textLight,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 12),
      ),
    );
  }
}
