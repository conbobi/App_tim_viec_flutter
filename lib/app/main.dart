import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/sqlite_service.dart';
import 'app.dart';
import 'app_initializer.dart';
import 'package:google_fonts/google_fonts.dart';
void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await SQLiteService.init(); // Đảm bảo init xong mới chạy app
      await AppInitializer.init();
    runApp(ProviderScope(child: App()));
  } catch (e) {
    print("CRITICAL ERROR: $e");
    // Có thể hiện một màn hình lỗi ở đây
  }

}
