// domain/auth/repositories/auth_repository_impl.dart

import '../models/user_model.dart';
import 'auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// ❌ Xóa import cũ
// import '../../../../core/services/database_service.dart'; 
// import '../../../core/services/firebase_auth_service.dart';

// ✅ Thêm import mới
import '../../../core/services/local_auth_service.dart'; 
import '../../../core/services/sqlite_service.dart';

class AuthRepositoryImpl implements AuthRepository {
  // ✅ Thay đổi dependency
  final LocalAuthService _authService;
  final SQLiteService _dbService; 

  // ✅ Cập nhật constructor
  AuthRepositoryImpl(this._authService, this._dbService);

@override
Future<void> updateProfile(UserModel user) async {
  try {
    // Chuyển model sang Map, lưu ý SQLiteService.update nhận (table, id, data)
    final data = user.toSqlite();
    
    // Loại bỏ password_hash hoặc các trường không cần cập nhật nếu cần
// 2. Gọi hàm update đúng cú pháp của SQLiteService
    // Chúng ta truyền: Tên bảng, Dữ liệu Map, Điều kiện where, và Giá trị của điều kiện
    await _dbService.update(
      'users', 
      data, 
      where: 'id = ?', 
      whereArgs: [user.id],
    );
  } catch (e) {
    throw Exception("Cập nhật hồ sơ thất bại: $e");
  }
}
  // -----------------------------
  // LOGIN
  // -----------------------------
  @override
  Future<UserModel> login(String email, String password) async {
    // 1. Gọi Service đăng nhập cục bộ (xác thực và tìm hồ sơ trong bảng users)
    // LocalAuthService trả về Map<String, dynamic> nếu thành công
    final userDataMap = await _authService.login(email, password);
    
    if (userDataMap == null) {
      throw Exception("Đăng nhập thất bại: Sai email hoặc mật khẩu.");
    }

    // 2. Convert từ Map<String, dynamic> của SQLite sang UserModel
    // ✅ Yêu cầu UserModel phải có factory UserModel.fromSqlite(Map<String, dynamic> map)
    return UserModel.fromSqlite(userDataMap); 
  }

  // -----------------------------
  // REGISTER
  // -----------------------------
  @override
  Future<UserModel> register({
    required String email,
    required String password,
    required UserRole role,
    String? fullName,
    String? companyName,
    String? taxCode,
  }) async {
    // 1. Tạo Map người dùng từ các tham số (chưa có ID và Hash)
    // ✅ Yêu cầu UserModel phải có toSqlite()
    final initialMap = UserModel(
      id: '', // ID tạm, sẽ được LocalAuthService ghi đè
      email: email,
      role: role,
      fullName: fullName,
      companyName: companyName,
      taxCode: taxCode,
    ).toSqlite();
    
    // 2. Gọi LocalAuthService để:
    //    a. Hash mật khẩu
    //    b. Tạo ID mới
    //    c. Chèn bản ghi hoàn chỉnh vào bảng 'users' của SQLite
    final registeredUserMap = await _authService.register(
      userMap: initialMap,
      rawPassword: password,
    );
    
    // 3. Trả về UserModel từ dữ liệu đã lưu
    return UserModel.fromSqlite(registeredUserMap);
  }

  // -----------------------------
  // LOGOUT
  // -----------------------------
  @override
  Future<void> logout() async {
    // Logout cục bộ
    await _authService.logout();
    // Logic clear session/cache nếu cần
  }
}

// -----------------------------
// PROVIDER
// -----------------------------
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // ✅ Cập nhật Provider để watch các Service mới
  final authService = ref.watch(localAuthServiceProvider); 
  final dbService = ref.watch(sqliteServiceProvider);
  
  return AuthRepositoryImpl(authService, dbService);
});