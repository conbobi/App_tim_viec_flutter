import '../models/user_model.dart';

abstract class AuthRepository {
  // Login vẫn giữ nguyên email/pass
  Future<UserModel> login(String email, String password);

  // Register cần nhận thêm Role và thông tin phụ
  Future<UserModel> register({
    required String email,
    required String password,
    required UserRole role, // Bắt buộc phải có vai trò
    String? fullName,
    String? companyName,    // Chỉ có nếu là recruiter
    String? taxCode,        // Chỉ có nếu là recruiter
  });
Future<void> updateProfile(UserModel user);
  Future<void> logout();
}