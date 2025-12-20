import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/jobs/models/job_model.dart';
import '../../../domain/jobs/repositories/job_repository.dart';
import '../../../app/session/auth_state_provider.dart';
// Thay thế Cloudinary bằng StorageService
import '../../../core/services/storage_service.dart'; 
import '../../../core/utils/string_utils.dart';
import '../../../domain/jobs/repositories/job_repository_impl.dart';
import 'job_detail_viewmodel.dart';
import 'job_list_viewmodel.dart';
import '../viewmodels/job_list_viewmodel.dart';
class JobPostState {
  final bool isLoading;
  final String? error;
  JobPostState({this.isLoading = false, this.error});
}

class JobPostViewModel extends StateNotifier<JobPostState> {
  final JobRepository _repo;
  final Ref _ref;
  // Khai báo StorageService thay vì Cloudinary
  final StorageService _storageService;

  JobPostViewModel(this._repo, this._ref, this._storageService) : super(JobPostState());
  //cap nhat edit du lieu job
  // Trong file features/jobs/viewmodels/job_post_viewmodel.dart

Future<bool> updateJob({
  required String jobId,
  required String title,
  required String description,
  required String requirements,
  required String benefits,
  required String email,
  required DateTime deadline,
  required String salary,
  required String location,
  List<File> imageFiles = const [],
}) async {
  state = JobPostState(isLoading: true);
  try {
    // 1. Lấy dữ liệu hiện tại từ database để lấy danh sách ảnh cũ
    final currentJob = await _repo.getJobDetail(jobId);
    if (currentJob == null) throw Exception("Không tìm thấy bài đăng để cập nhật");

    // 2. Lấy thông tin User
    final user = _ref.read(authStateProvider).user;
    if (user == null) throw Exception("Bạn chưa đăng nhập");

    // 3. Logic xử lý ảnh:
    // Mặc định finalImagePaths sẽ là danh sách ảnh cũ đang có trong DB
    List<String> finalImagePaths = currentJob.images;

    // Nếu người dùng có chọn file mới từ máy (imageFiles không rỗng)
    if (imageFiles.isNotEmpty) {
      print("Phát hiện ảnh mới, đang tiến hành lưu...");
      finalImagePaths = await _storageService.saveMultipleFiles(
        imageFiles, 
        bucketName: 'job_images'
      );
    } else {
      print("Không có ảnh mới, giữ nguyên ${finalImagePaths.length} ảnh cũ.");
    }

    // 4. Tạo Model đã cập nhật
    final updatedJob = JobModel(
      id: jobId,
      recruiterId: user.id,
      title: title,
      description: description,
      requirements: requirements,
      benefits: benefits,
      contactEmail: email,
      deadline: deadline,
      images: finalImagePaths, // Sử dụng danh sách ảnh đã quyết định ở trên
      salary: salary,
      location: location,
      salaryLabel: StringUtils.determineSalaryLabel(salary),
      createdAt: currentJob.createdAt, // Giữ nguyên ngày tạo gốc
      updatedAt: DateTime.now(),       // Cập nhật ngày sửa
    );

    // 5. Gọi Repository để thực thi lưu vào SQLite
    await _repo.updateJob(updatedJob);
    _ref.invalidate(jobDetailViewModelProvider(jobId));
    _ref.invalidate(jobListProvider);
    _ref.invalidate(recruiterJobListViewModelProvider);
    state = JobPostState(isLoading: false);
    return true;
  } catch (e) {
    print("Lỗi khi cập nhật bài đăng: $e");
    state = JobPostState(isLoading: false, error: e.toString());
    return false;
  }
}
//them du lieu job
  Future<bool> postJob({
    required String title,
    required String description,
    required String requirements,
    required String benefits,
    required String email,
    required DateTime deadline,
    required String salary,
    required String location,
    List<File> imageFiles = const [],
  }) async {
    state = JobPostState(isLoading: true);
    
    try {
      // 1. Lấy thông tin User hiện tại
      final user = _ref.read(authStateProvider).user;
      if (user == null) throw Exception("Bạn chưa đăng nhập");

      // 2. BƯỚC QUAN TRỌNG: Lưu ảnh vào bộ nhớ máy (SQLite sẽ lưu đường dẫn này)
      // Chúng ta sử dụng hàm saveMultipleFiles bạn vừa định nghĩa
      print("Đang xử lý ${imageFiles.length} ảnh. File đầu tiên: ${imageFiles.isNotEmpty ? imageFiles[0].path : 'Không có'}");
      final List<String> localImagePaths = await _storageService.saveMultipleFiles(
        imageFiles,
        bucketName: 'job_images', // Phân loại vào thư mục job_images
      );

      // 3. Tính toán nhãn lương tự động
      final String autoLabel = StringUtils.determineSalaryLabel(salary);

      // 4. Tạo Model Job mới
      final newJob = JobModel(
        // Sử dụng timestamp làm ID tạm thời nếu chưa có logic sinh ID khác
        id: DateTime.now().millisecondsSinceEpoch.toString(), 
        recruiterId: user.id,
        title: title,
        description: description,
        requirements: requirements,
        benefits: benefits,
        contactEmail: email,
        deadline: deadline,
        // ✅ Lưu danh sách đường dẫn file nội bộ vào đây
        images: localImagePaths, 
        salary: salary,
        location: location,
        salaryLabel: autoLabel,
      );

      // 5. Lưu vào Database (SQLite thông qua Repository)
      await _repo.createJob(newJob);
      _ref.invalidate(jobListProvider);
      _ref.invalidate(recruiterJobListViewModelProvider);
      state = JobPostState(isLoading: false);
      return true; 
    } catch (e) {
      state = JobPostState(isLoading: false, error: e.toString());
      return false;
    }
  }
}

// ---------------------------------------------------------
// CẬP NHẬT PROVIDER
// ---------------------------------------------------------
final jobPostViewModelProvider = StateNotifierProvider.autoDispose<JobPostViewModel, JobPostState>((ref) {
  final repo = ref.watch(jobRepositoryProvider);
  // Watch storageServiceProvider thay vì Cloudinary
  final storage = ref.watch(storageServiceProvider); 
  
  return JobPostViewModel(repo, ref, storage);
});