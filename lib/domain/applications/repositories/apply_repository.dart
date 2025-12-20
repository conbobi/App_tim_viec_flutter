// domain/applications/repositories/apply_repository.dart

import '../../../domain/applications/models/application_model.dart';

abstract class ApplyRepository {
  // Hàm chính để nộp hồ sơ. Nhận file path và ApplicationModel
  Future<void> applyForJob({
    required ApplicationModel application,
    required String filePath, // Đường dẫn tạm thời của file CV
  });

  // Có thể thêm các hàm khác sau này (ví dụ: getApplicationsByJob, getApplicationsBySeeker)
  Future<List<ApplicationModel>> getApplicationsForRecruiter(String recruiterId);

  // THÊM DÒNG NÀY VÀO ĐÂY
  Future<List<ApplicationModel>> getApplicationsForSeeker(String seekerId);

  Future<void> updateApplicationStatus(String applicationId, String newStatus);
}