import 'package:app_tim_viec_flutter/domain/jobs/models/job_filter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/session/auth_state_provider.dart';
import '../../../../domain/jobs/models/job_model.dart';
import '../../../../domain/jobs/repositories/job_repository.dart';
import '../../../domain/jobs/repositories/job_repository_impl.dart';

// Provider này chịu trách nhiệm gọi repo.getJobs()
// Khi provider này bị invalidate, nó sẽ gọi lại hàm getJobs() và UI sẽ tự cập nhật.
final jobListProvider = FutureProvider.autoDispose.family<List<JobModel>, JobFilter?>((ref, filter) async {
  final repo = ref.watch(jobRepositoryProvider);
  return repo.getJobs(filter: filter);
});
// Provider cho Recruiter Jobs
final recruiterJobListViewModelProvider = 
    StateNotifierProvider<RecruiterJobListViewModel, AsyncValue<List<JobModel>>>((ref) {
  final repo = ref.watch(jobRepositoryProvider);
  final userId = ref.watch(authStateProvider).user?.id;
  // Báo lỗi nếu Recruiter không có UID (chưa đăng nhập)
  if (userId == null) {
      throw Exception("Recruiter ID is required to fetch job list.");
  }
  return RecruiterJobListViewModel(repo, userId);
});

class RecruiterJobListViewModel extends StateNotifier<AsyncValue<List<JobModel>>> {
  final JobRepository _jobRepository;
  final String _recruiterId;

  RecruiterJobListViewModel(this._jobRepository, this._recruiterId) : super(const AsyncValue.loading()) {
    fetchRecruiterJobs();
  }

  // Lấy danh sách bài đăng theo mã nhà tuyển dụng
  Future<void> fetchRecruiterJobs() async {
    state = const AsyncValue.loading();
    try {
      final jobs = await _jobRepository.getJobsByRecruiterId(_recruiterId);
      state = AsyncValue.data(jobs);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}