// domain/jobs/models/job_model.dart
import 'dart:convert';
class JobModel {
  final String id; // maBaiDang
  final String recruiterId; // maNhaTuyenDung
  final String title; // Tieu_De
  final String description; // Mo_Ta
  final String requirements; // Yeu_Cau_CV
  final String benefits; // Quyen_Loi
  final String contactEmail; // Email_Lien_He
  final DateTime deadline; // thoiGianHetHan
  final List<String> images; // hinhAnh
  final String salary;   // Map với cột 'Muc_Luong'
  final String location; // Map với cột 'Dia_Diem'
    final String? salaryLabel;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const JobModel({
    required this.id,
    required this.recruiterId,
    required this.title,
    required this.description,
    required this.requirements,
    required this.benefits,
    required this.contactEmail,
    required this.deadline,
    this.images = const [],
    required this.salary,
    required this.location,
    this.salaryLabel,
    this.createdAt,
    this.updatedAt,
  });
// Thêm Factory để chuyển đổi từ Map của SQLite
factory JobModel.fromSqlite(Map<String, dynamic> map) {
    // SQLite lưu DateTime dưới dạng INTEGER
    final deadlineTimestamp = map['deadline'] as int; 
    
    final createdAtTimestamp = map['created_at'] as int?; 
    
    // Lưu ý: List<String> (images) phải được lưu dưới dạng TEXT (JSON string) trong SQLite
    final imagesJson = map['images'] as String? ?? '[]';
    final imagesList = (jsonDecode(imagesJson) as List).cast<String>();

    return JobModel(
        id: map['id'] as String,
        recruiterId: map['recruiter_id'] as String,
        title: map['title'] as String,
        description: map['description'] as String,
        requirements: map['requirements'] as String,
        benefits: map['benefits'] as String,
        contactEmail: map['contact_email'] as String,
        deadline: DateTime.fromMillisecondsSinceEpoch(deadlineTimestamp),
        images: imagesList,
        salary: map['salary'] as String,
        location: map['location'] as String,
        salaryLabel: map['salary_label'] as String?,
        createdAt: createdAtTimestamp != null ? DateTime.fromMillisecondsSinceEpoch(createdAtTimestamp) : null,
        // ... (updatedAt tương tự)
    );
}

// Thêm hàm chuyển đổi sang Map để chèn vào SQLite
Map<String, dynamic> toSqlite() {
    // List<String> phải chuyển sang JSON string trước khi lưu vào SQLite TEXT
    final imagesJson = jsonEncode(images); 

    return {
        'id': id, 
        'recruiter_id': recruiterId,
        'title': title,
        'description': description,
        'requirements': requirements,
        'benefits': benefits,
        'contact_email': contactEmail,
        'deadline': deadline.millisecondsSinceEpoch, // Lưu INTEGER
        'images': imagesJson, // Lưu JSON string
        'salary': salary,
        'location': location,
        'salary_label': salaryLabel,
        'created_at': (createdAt ?? DateTime.now()).millisecondsSinceEpoch,
        // ...
    };
}
  // Convert từ JSON (Supabase/Firestore) sang Object
  factory JobModel.fromJson(Map<String, dynamic> json) {
    return JobModel(
      id: json['maBaiDang'] ?? '',
      recruiterId: json['maNhaTuyenDung'] ?? '',
      title: json['Tieu_De'] ?? '',
      description: json['Mo_Ta'] ?? '',
      requirements: json['Yeu_Cau_CV'] ?? '',
      benefits: json['Quyen_Loi'] ?? '',
      contactEmail: json['Email_Lien_He'] ?? '',
      deadline: DateTime.tryParse(json['thoiGianHetHan'] ?? '') ?? DateTime.now(),
      images: List<String>.from(json['hinhAnh'] ?? []),
      salaryLabel: json['Nhan_Luong'],
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
      salary: json['Muc_Luong'] ?? 'Thỏa thuận', // Giá trị mặc định nếu null
      location: json['Dia_Diem'] ?? 'Toàn quốc',
    );
  }

  // Convert từ Object sang JSON để đẩy lên Server
  Map<String, dynamic> toJson() {
    return {
      'maBaiDang': id,
      'maNhaTuyenDung': recruiterId,
      'Tieu_De': title,
      'Mo_Ta': description,
      'Yeu_Cau_CV': requirements,
      'Quyen_Loi': benefits,
      'Email_Lien_He': contactEmail,
      'thoiGianHetHan': deadline.toIso8601String(),
      'hinhAnh': images,
      'Muc_Luong': salary,
      'Nhan_Luong': salaryLabel,
      'Dia_Diem': location,
      
      // 'created_at' thường do server tự sinh
    };
  }
}