import '../core/services/supabase_service.dart';

class AppInitializer {
  static Future<void> init() async {
    await SupabaseService.init();
  }
}
