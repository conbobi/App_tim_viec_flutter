import 'package:flutter/material.dart';

class AppTheme {
  // Private constructor để chặn việc khởi tạo class này (new AppTheme())
  // Vì ta chỉ dùng các biến static
  AppTheme._();

  // Định nghĩa màu chủ đạo (Primary Color)
  static const Color _primaryColor = Colors.blue;

  /// Cấu hình Light Theme (Giao diện sáng)
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: _primaryColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _primaryColor,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black),
      titleTextStyle: TextStyle(
        color: Colors.black, 
        fontSize: 20, 
        fontWeight: FontWeight.bold
      ),
    ),
    // Bạn có thể thêm cấu hình cho Button, Input... ở đây
  );

  /// Cấu hình Dark Theme (Giao diện tối)
  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: _primaryColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _primaryColor,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF121212), // Màu đen dịu
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: Color(0xFF121212),
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white, 
        fontSize: 20, 
        fontWeight: FontWeight.bold
      ),
    ),
  );
}