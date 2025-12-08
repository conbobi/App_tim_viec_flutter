// domain/jobs/models/job_model.dart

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
    this.createdAt,
    this.updatedAt,
  });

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
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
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
      // 'created_at' thường do server tự sinh
    };
  }
}