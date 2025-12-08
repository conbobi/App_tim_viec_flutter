import '../../../../core/services/auth_service.dart';
import '../models/user_model.dart';
import 'auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/database_service.dart';
class AuthRepositoryImpl implements AuthRepository {
  final AuthService _service;
  final DatabaseService _dbService; // Thêm biến này
  AuthRepositoryImpl(this._service, this._dbService);

  @override
  Future<UserModel> login(String email, String password) async {
    // 1. Gọi Service đăng nhập
    final supabaseUser = await _service.login(email, password);
    
    // 2. Lấy metadata (dữ liệu phụ) từ Supabase User
    final metadata = supabaseUser.userMetadata ?? {};

    // 3. Convert sang UserModel của app
    // Helper parse role từ metadata
    final roleStr = metadata['role'] as String? ?? 'candidate';
    final role = roleStr == 'recruiter' ? UserRole.recruiter : UserRole.candidate;

    return UserModel(
      id: supabaseUser.id,
      email: supabaseUser.email ?? '',
      role: role,
      fullName: metadata['full_name'],
      avatar: metadata['avatar_url'],
      companyName: metadata['company_name'],
      taxCode: metadata['tax_code'],
    );
  }

  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required UserRole role,
    String? fullName,
    String? companyName,
    String? taxCode,
  }) async {
    // 1. Chuẩn bị metadata để lưu vào Supabase
    // Supabase cho phép lưu thông tin phụ vào trường 'data'
    final Map<String, dynamic> metadata = {
      'role': role == UserRole.recruiter ? 'recruiter' : 'candidate',
      'full_name': fullName,
    };

    // Nếu là Nhà tuyển dụng thì lưu thêm thông tin công ty
    if (role == UserRole.recruiter) {
      metadata['company_name'] = companyName;
      metadata['tax_code'] = taxCode;
    }

    // 2. Gọi Service đăng ký kèm metadata
    final supabaseUser = await _service.register(email, password, metadata: metadata);
// BƯỚC 2: Lưu thông tin chi tiết vào Database (Bảng 'users')
    final userProfile = {
      'id': supabaseUser.id, // Quan trọng: ID phải khớp với Auth ID
      'email': email,
      'full_name': fullName,
      'role': role == UserRole.recruiter ? 'recruiter' : 'candidate',
      'company_name': companyName,
      'tax_code': taxCode,
      // 'avatar_url': null (chưa có ảnh thì thôi)
    };
    try {
       await _dbService.createUserProfile(userProfile);
    } catch (e) {
       // Nếu lưu DB lỗi, có thể cân nhắc xóa user bên Auth đi (Rollback)
       // await _authService.deleteUser(supabaseUser.id);
       throw Exception("Lỗi khi lưu hồ sơ: $e");
    }
    // 3. Trả về UserModel ngay lập tức
    return UserModel(
      id: supabaseUser.id,
      email: supabaseUser.email ?? '',
      role: role,
      fullName: fullName,
      companyName: companyName,
      taxCode: taxCode,
    );
  }

  @override
  Future<void> logout() async {
    await _service.logout();
  }
}

// Provider nối Service vào Repository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final authService = ref.watch(authServiceProvider);
  // Lấy thêm DatabaseService
  final dbService = ref.watch(databaseServiceProvider);
  return AuthRepositoryImpl(authService, dbService);
});