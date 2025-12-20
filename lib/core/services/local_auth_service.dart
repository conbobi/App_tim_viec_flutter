import 'dart:convert';
import 'package:crypto/crypto.dart'; // Để hash mật khẩu
import 'package:uuid/uuid.dart';     // Để tạo User ID cục bộ
import 'sqlite_service.dart';        // Service DB cục bộ
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Provider cho LocalAuthService
final localAuthServiceProvider = Provider<LocalAuthService>((ref) {
  // LocalAuthService cần SqliteService để truy cập bảng users
  final sqliteService = ref.watch(sqliteServiceProvider);
  return LocalAuthService(sqliteService);
});

class LocalAuthService {
  final SQLiteService _dbService;
  final Uuid _uuid = const Uuid();

  LocalAuthService(this._dbService);
  
  // Hàm Hash mật khẩu đơn giản (Nên dùng thư viện bcrypt trong thực tế)
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  // 1. LOGIN (Xác thực người dùng)
  // Trả về Map<String, dynamic> của người dùng nếu thành công
  Future<Map<String, dynamic>?> login(String email, String password) async {
    final hashedPassword = _hashPassword(password);
    
    // Truy vấn bảng users: Tìm bản ghi khớp email VÀ password_hash
    final List<Map<String, dynamic>> results = await _dbService.query(
      'users',
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email, hashedPassword],
    );

    if (results.isNotEmpty) {
      return results.first;
    }
    return null; // Đăng nhập thất bại
  }

  // 2. REGISTER (Đăng ký người dùng)
  // Cập nhật Map người dùng với password_hash và ID, sau đó chèn vào DB
  Future<Map<String, dynamic>> register({
    required Map<String, dynamic> userMap, 
    required String rawPassword,
  }) async {
    try {
    final hashedPassword = _hashPassword(rawPassword);
    final userId = _uuid.v4();

    final Map<String, dynamic> finalMap = {
      ...userMap,
      'id': userId,
      'password_hash': hashedPassword,
    };
    
    // In ra Map để kiểm tra trước khi chèn
    print("Dữ liệu chuẩn bị chèn: $finalMap");

    final result = await _dbService.insert('users', finalMap);
    
    print("Kết quả chèn (Row ID): $result"); // Nếu > 0 là thành công
    return finalMap;
  } catch (e) {
    print("LỖI KHI INSERT USER: $e"); // Đây là nơi sẽ hiện lỗi thực sự
    rethrow;
  }
  }

  // 3. LOGOUT (Cục bộ)
  Future<void> logout() async {
    // Với Local Auth, logout thường chỉ là xóa token hoặc session cục bộ.
    // Trong trường hợp này, ta có thể không làm gì hoặc reset trạng thái session
    print('Local user logged out.');
  }
  
  // 4. GET CURRENT USER (Mô phỏng)
  // Trong ứng dụng thực, bạn sẽ đọc ID/token từ SharedPreferences/SecureStorage
  Future<Map<String, dynamic>?> getCurrentUser() async {
    // Giả sử SessionManager giữ ID. Ở đây ta trả về null.
    return null;
  }
}