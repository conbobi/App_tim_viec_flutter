// features/applications/viewmodels/application_viewmodel.dart
import 'seeker_applications_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/session/auth_state_provider.dart';
import '../../../../domain/applications/models/application_model.dart';
import '../../../../domain/applications/repositories/apply_repository_impl.dart';
import '../../../../domain/jobs/models/job_model.dart';
import 'package:file_picker/file_picker.dart'; // ⚠️ Cần thêm package file_picker
import '../../../../domain/applications/repositories/apply_repository.dart';
final applicationViewModelProvider = Provider.autoDispose((ref) {
  final repo = ref.watch(applyRepositoryProvider);
  final seekerId = ref.watch(authStateProvider).user?.id;
  return ApplicationViewModel(repo, seekerId, ref);

});

class ApplicationViewModel {
  final ApplyRepository _applyRepository;
  final String? _seekerId;
final Ref _ref;
  ApplicationViewModel(this._applyRepository, this._seekerId, this._ref);

  // Hàm chính thực hiện nộp hồ sơ
  Future<bool> applyForJob({
    required JobModel job, // Bài đăng (chứa jobId, recruiterId, title)
    required String filePath, // Đường dẫn file CV đã chọn
    required String applicationTitle, // Tiêu đề CV (tên người nộp/chức danh)
  }) async {
    if (_seekerId == null) {
      // Xử lý lỗi: Người dùng chưa đăng nhập
      return false;
    }
    
    // 1. Tạo Application Model với các thông tin đã có
    final application = ApplicationModel(
      seekerId: _seekerId,
      jobId: job.id,
      recruiterId: job.recruiterId,
      title: applicationTitle, 
      cvFileId: '', // Sẽ được gán trong Repository sau khi upload
      appliedDate: DateTime.now(),
      status: 'Chờ duyệt',
    );
    
    try {
      // 2. Gọi Repository để upload file và insert DB
      await _applyRepository.applyForJob(
        application: application, 
        filePath: filePath,
      );
      _ref.invalidate(seekerApplicationsViewModelProvider);
      return true; // Thành công
    } catch (e) {
      // Xử lý lỗi nộp hồ sơ
      print('Lỗi nộp hồ sơ: $e');
      return false; // Thất bại
    }
  }
}