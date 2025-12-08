import 'package:supabase_flutter/supabase_flutter.dart';
// Import đúng file constants mới
import '../constants/app_constants.dart'; 

class SupabaseService {
  static late SupabaseClient client;

  static Future<void> init() async {
    final supabase = await Supabase.initialize(
      // Gọi thông qua tên Class bạn vừa tạo
      url: AppConstants.supabaseUrl, 
      anonKey: AppConstants.supabaseAnonKey,
    );

    client = supabase.client;
  }
}