import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/jobs/models/job_model.dart';
import '../../../domain/jobs/repositories/job_repository.dart';
import '../../../domain/jobs/repositories/job_repository_impl.dart';

// ViewModel quản lý state của 1 bài đăng cụ thể
class SeekerJobDetailViewModel extends StateNotifier<AsyncValue<JobModel?>> {
  final JobRepository _repo;
  final String jobId;

  // Truyền jobId vào constructor để tự động fetch
  SeekerJobDetailViewModel(this._repo, this.jobId) : super(const AsyncValue.loading()) {
    fetchJobDetail();
  }

  Future<void> fetchJobDetail() async {
    try {
      state = const AsyncValue.loading();
      final job = await _repo.getJobDetail(jobId);
      state = AsyncValue.data(job);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

// Dùng .family để truyền tham số (String jobId) vào Provider
final seekerJobDetailViewModelProvider = StateNotifierProvider.family.autoDispose<SeekerJobDetailViewModel, AsyncValue<JobModel?>, String>((ref, jobId) {
  final repo = ref.watch(jobRepositoryProvider);
  return SeekerJobDetailViewModel(repo, jobId);
});