// 1. Tạo Enum để định danh vai trò
enum UserRole { candidate, recruiter }

class UserModel {
  final String id;
  final String email;
  final String? fullName;
  final String? avatar; // Thêm ảnh đại diện
  final UserRole role;  // Thêm vai trò

  // Các trường riêng cho Nhà tuyển dụng
  final String? companyName;
  final String? taxCode;
// Thêm vào bên trong class UserModel
UserModel copyWith({
  String? id,
  String? email,
  String? fullName,
  String? avatar,
  UserRole? role,
  String? companyName,
  String? taxCode,
}) {
  return UserModel(
    id: id ?? this.id,
    email: email ?? this.email,
    fullName: fullName ?? this.fullName,
    avatar: avatar ?? this.avatar,
    role: role ?? this.role,
    companyName: companyName ?? this.companyName,
    taxCode: taxCode ?? this.taxCode,
  );
}
  const UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.fullName,
    this.avatar,
    this.companyName,
    this.taxCode,
  });
factory UserModel.fromSqlite(Map<String, dynamic> map) {
    final roleStr = map['role'] as String? ?? 'candidate';
    final roleEnum = roleStr == 'recruiter' ? UserRole.recruiter : UserRole.candidate;
    
    return UserModel(
        id: map['id'] as String,
        email: map['email'] as String,
        role: roleEnum,
        fullName: map['full_name'] as String?,
        avatar: map['avatar'] as String?, // Ánh xạ tới cột 'avatar'
        companyName: map['company_name'] as String?,
        taxCode: map['tax_code'] as String?,
    );
}

// Thêm hàm chuyển đổi sang Map để chèn vào SQLite
Map<String, dynamic> toSqlite() {
    return {
        'id': id,
        'email': email,
        // ✅ Lưu ý: Password hash phải được thêm vào Map này tại tầng Repository/Service
        'full_name': fullName,
        'role': role == UserRole.recruiter ? 'recruiter' : 'candidate',
        'avatar': avatar,
        'company_name': companyName,
        'tax_code': taxCode,
        'created_at': DateTime.now().millisecondsSinceEpoch, // Lưu timestamp
    };
}
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Helper để parse chuỗi 'recruiter' thành Enum
    final roleStr = json['role'] as String? ?? 'candidate';
    final roleEnum = roleStr == 'recruiter' ? UserRole.recruiter : UserRole.candidate;

    return UserModel(
      id: json['id'],
      email: json['email'],
      fullName: json['full_name'],
      avatar: json['avatar_url'], // Map với field Cloudinary
      role: roleEnum,
      companyName: json['company_name'],
      taxCode: json['tax_code'],
    );
  }
  
  // Helper check nhanh
  bool get isRecruiter => role == UserRole.recruiter;
}