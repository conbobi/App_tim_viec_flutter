// domain/applications/models/application_model.dart

class ApplicationModel {
  final String? id; // maDonUngTuyen
  final String seekerId; // maNguoiTimViec
  final String jobId; // maBaiDang
  final String recruiterId; // maNhaTuyenDung
  final String title; // Tieu_De_CV (Tên CV/Chức danh ứng tuyển)
  final String cvFileId; // ID của file CV trên Supabase Storage
  final DateTime appliedDate; // Ngay_Nop
  final String status; // Trang_Thai_Duyet ('Chờ duyệt', 'Đã duyệt', 'Từ chối')

  const ApplicationModel({
    this.id,
    required this.seekerId,
    required this.jobId,
    required this.recruiterId,
    required this.title,
    required this.cvFileId,
    required this.appliedDate,
    this.status = 'Chờ duyệt', // Mặc định khi mới nộp
  });
// Thêm Factory để chuyển đổi từ Map của SQLite
factory ApplicationModel.fromSqlite(Map<String, dynamic> map) {
    // SQLite lưu DateTime dưới dạng INTEGER (millisecondsSinceEpoch)
    final appliedTimestamp = map['applied_date'] as int; 
    
    return ApplicationModel(
        id: map['id'] as String?,
        seekerId: map['seeker_id'] as String,
        jobId: map['job_id'] as String,
        recruiterId: map['recruiter_id'] as String,
        title: map['title'] as String, 
        cvFileId: map['cv_file_id'] as String,
        appliedDate: DateTime.fromMillisecondsSinceEpoch(appliedTimestamp),
        status: map['status'] as String,
    );
}

// Thêm hàm chuyển đổi sang Map để chèn vào SQLite
Map<String, dynamic> toSqlite() {
    final map = {
        'seeker_id': seekerId,
        'job_id': jobId,
        'recruiter_id': recruiterId,
        'title': title,
        'cv_file_id': cvFileId, 
        'applied_date': appliedDate.millisecondsSinceEpoch,
        'status': status,
    };
    if (id != null) map['id'] = id!; // Chỉ thêm nếu đã có id
    return map;
}
  Map<String, dynamic> toJson() {
    return {
      // 'maDonUngTuyen' (id) thường do DB tự tạo
      'maNguoiTimViec': seekerId,
      'maBaiDang': jobId,
      'maNhaTuyenDung': recruiterId,
      'Tieu_De_CV': title,
      'CV_File_ID': cvFileId, // Lưu ID file đã upload
      'Ngay_Nop': appliedDate.toIso8601String(),
      'Trang_Thai_Duyet': status,
    };
  }

  // Factory cho FromJson nếu cần hiển thị danh sách
  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
      return ApplicationModel(
          id: json['maDonUngTuyen'] as String?,
          seekerId: json['maNguoiTimViec'] as String,
          jobId: json['maBaiDang'] as String,
          recruiterId: json['maNhaTuyenDung'] as String,
          title: json['Tieu_De_CV'] as String,
          cvFileId: json['CV_File_ID'] as String,
          appliedDate: DateTime.parse(json['Ngay_Nop'] as String),
          status: json['Trang_Thai_Duyet'] as String,
      );
  }
}