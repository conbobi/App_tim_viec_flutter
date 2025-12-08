import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'supabase_service.dart'; // Đảm bảo import đúng đường dẫn file này

class AuthService {
  // Lấy client từ SupabaseService
  final supabase = SupabaseService.client;

  // 1. Đổi tên từ 'signIn' thành 'login' để khớp với Repository
  Future<User> login(String email, String password) async {
    final response = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
    
    // Kiểm tra null safety: Nếu user null thì quăng lỗi để Repository bắt
    if (response.user == null) {
      throw Exception('Đăng nhập thất bại: Không tìm thấy user');
    }
    
    return response.user!;
  }

 // CẬP NHẬT: Thêm tham số optional 'metadata'
  Future<User> register(String email, String password, {Map<String, dynamic>? metadata}) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
      data: metadata, // Truyền metadata vào đây để Supabase lưu lại
    );

    if (response.user == null) throw Exception('Đăng ký thất bại');
    return response.user!;
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
  }
  
  User? get currentUser => supabase.auth.currentUser;
}

// Provider (giữ nguyên)
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});