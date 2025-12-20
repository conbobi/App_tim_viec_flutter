// domain/applications/repositories/apply_repository_impl.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/database_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../domain/applications/models/application_model.dart';
import 'apply_repository.dart';
import '../../../core/utils/string_utils.dart';
class ApplyRepositoryImpl implements ApplyRepository {
  final DatabaseService _dbService;
  final StorageService _storageService;

  ApplyRepositoryImpl(this._dbService, this._storageService);
// Lấy các đơn nộp vào các bài của nhà tuyển dụng này
Future<List<ApplicationModel>> getApplicationsForRecruiter(String recruiterId) async {
  final results = await _dbService.getWhere('DonUngTuyen', 'recruiter_id', recruiterId);
  return results.map((json) => ApplicationModel.fromSqlite(json)).toList();
}

  @override
  Future<void> applyForJob({
    required ApplicationModel application,
    required String filePath,
  }) async {
    try {
      // Tên file gốc (chứa seekerId, title, có thể có dấu/khoảng trắng)
      final originalFileName = '${application.seekerId}_${application.title}';
      
      // 🎯 SỬ DỤNG HÀM CHUẨN HÓA TỪ UTILS
      final safeFileName = StringUtils.toSafeFileName(originalFileName);
      
      // 1. Upload CV file lên Supabase Storage
      final fileId = await _storageService.uploadFile(
        bucketName: 'cv_files', 
        filePath: filePath,
        fileExtension: 'pdf', 
        fileName: safeFileName, // Sử dụng tên đã chuẩn hóa
      );

      // 2. Tạo ApplicationModel cuối cùng với ID file đã upload
      final finalApplication = application.copyWith(cvFileId: fileId);

      // 3. Lưu data đơn ứng tuyển vào database (table DonUngTuyen)
      await _dbService.insert('DonUngTuyen', finalApplication.toSqlite());
      
    } catch (e) {
      rethrow; 
    }
  }
  // Thêm hàm này vào class ApplyRepositoryImpl
@override
Future<List<ApplicationModel>> getApplicationsForSeeker(String seekerId) async {
  // Lấy danh sách đơn từ bảng DonUngTuyen dựa trên seeker_id
  final results = await _dbService.getWhere('DonUngTuyen', 'seeker_id', seekerId);
  return results.map((json) => ApplicationModel.fromSqlite(json)).toList();
}
  // Thêm vào trong class ApplyRepositoryImpl
// lib/domain/applications/repositories/apply_repository_impl.dart

@override
Future<void> updateApplicationStatus(String applicationId, String newStatus) async {
  try {
    // SỬA Ở ĐÂY: Truyền đúng 3 tham số theo thứ tự của DatabaseService:
    // 1. Tên bảng ('DonUngTuyen')
    // 2. ID của bản ghi (applicationId)
    // 3. Dữ liệu cần cập nhật ({'status': newStatus})
    await _dbService.update(
      'DonUngTuyen',
      applicationId,
      {'status': newStatus},
    );
  } catch (e) {
    rethrow;
  }
}
}

// Provider
final applyRepositoryProvider = Provider<ApplyRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  final storageService = ref.watch(storageServiceProvider);
  return ApplyRepositoryImpl(dbService, storageService);
});

// Thêm copyWith vào ApplicationModel để Repository có thể gán fileId
extension ApplicationModelCopyWith on ApplicationModel {
    ApplicationModel copyWith({
        String? id,
        String? seekerId,
        String? jobId,
        String? recruiterId,
        String? title,
        String? cvFileId,
        DateTime? appliedDate,
        String? status,
    }) {
        return ApplicationModel(
            id: id ?? this.id,
            seekerId: seekerId ?? this.seekerId,
            jobId: jobId ?? this.jobId,
            recruiterId: recruiterId ?? this.recruiterId,
            title: title ?? this.title,
            cvFileId: cvFileId ?? this.cvFileId,
            appliedDate: appliedDate ?? this.appliedDate,
            status: status ?? this.status,
        );
    }
    
}
