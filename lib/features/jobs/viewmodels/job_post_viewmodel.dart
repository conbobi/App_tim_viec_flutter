import 'dart:io'; // Import thêm thư viện IO để dùng File
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/jobs/models/job_model.dart';
import '../../../domain/jobs/repositories/job_repository.dart';
import '../../../domain/jobs/repositories/job_repository_impl.dart'; // Import Impl để lấy provider
import '../../../app/session/auth_state_provider.dart'; // Để lấy ID người dùng hiện tại
// Import Service và Provider của Cloudinary
import '../../../core/services/cloudinary_service.dart';
class JobPostState {
  final bool isLoading;
  final String? error;
  JobPostState({this.isLoading = false, this.error});
}

class JobPostViewModel extends StateNotifier<JobPostState> {
  final JobRepository _repo;
  final Ref _ref;
// Khai báo service upload
  final CloudinaryService _cloudinaryService;
  JobPostViewModel(this._repo, this._ref, this._cloudinaryService) : super(JobPostState());

  Future<bool> postJob({
    required String title,
    required String description,
    required String requirements,
    required String benefits,
    required String email,
    required DateTime deadline,
    List<File> imageFiles = const [],
  }) async {
    state = JobPostState(isLoading: true);
    
    try {
      // Lấy User ID hiện tại từ Session
      final user = _ref.read(authStateProvider).user;
      if (user == null) throw Exception("Bạn chưa đăng nhập");
// BƯỚC 1: Gọi hàm dùng chung để upload ảnh và lấy URL về
      // (Nếu không có ảnh thì list này rỗng, không sao cả)
      final List<String> uploadedImageUrls = await _cloudinaryService.uploadMultipleImages(imageFiles);
      final newJob = JobModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(), // Hoặc để rỗng cho Server tự sinh
        recruiterId: user.id,
        title: title,
        description: description,
        requirements: requirements,
        benefits: benefits,
        contactEmail: email,
        deadline: deadline,
        images: uploadedImageUrls, // Bỏ link ảnh vào đây
      );

      await _repo.createJob(newJob);
      
      state = JobPostState(isLoading: false);
      return true; // Thành công
    } catch (e) {
      state = JobPostState(isLoading: false, error: e.toString());
      return false; // Thất bại
    }
  }
}

// Update Provider để tiêm CloudinaryService vào
final jobPostViewModelProvider = StateNotifierProvider.autoDispose<JobPostViewModel, JobPostState>((ref) {
  final repo = ref.watch(jobRepositoryProvider);
  final cloudinary = ref.watch(cloudinaryServiceProvider); // Lấy service
  return JobPostViewModel(repo, ref, cloudinary); // Truyền vào
});