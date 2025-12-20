import 'package:flutter/widgets.dart';

import '../core/services/sqlite_service.dart';
class AppInitializer {
  static Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();
 await SQLiteService.init();
  }
}
