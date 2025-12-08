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

  const UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.fullName,
    this.avatar,
    this.companyName,
    this.taxCode,
  });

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