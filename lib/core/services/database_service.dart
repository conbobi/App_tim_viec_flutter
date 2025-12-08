import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DatabaseService {
  // Lấy client (giống bên Auth)
  SupabaseClient get supabase => Supabase.instance.client;

  // Hàm tạo User Profile
  Future<void> createUserProfile(Map<String, dynamic> userData) async {
    // Insert vào bảng 'users' (phải trùng tên bảng trên Supabase)
    await supabase.from('users').insert(userData);
  }
  // Hàm insert tổng quát: Nhận vào tên bảng (table) và dữ liệu (data)
  Future<void> insert(String table, Map<String, dynamic> data) async {
    await supabase.from(table).insert(data);
  }
  // Sau này thêm hàm getProfile, updateProfile ở đây...
}

final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});