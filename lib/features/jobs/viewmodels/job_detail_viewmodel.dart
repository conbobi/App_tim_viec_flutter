import 'package:app_tim_viec_flutter/features/jobs/viewmodels/job_list_viewmodel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/jobs/models/job_model.dart';
import '../../../domain/jobs/repositories/job_repository.dart';
import '../../../domain/jobs/repositories/job_repository_impl.dart';
// Sử dụng family để truyền jobId vào provider
final jobDetailViewModelProvider = StateNotifierProvider.family<JobDetailViewModel, AsyncValue<JobModel?>, String>((ref, jobId) {
  final repo = ref.watch(jobRepositoryProvider);
  return JobDetailViewModel(repo, jobId, ref);

});

class JobDetailViewModel extends StateNotifier<AsyncValue<JobModel?>> {
  final JobRepository _repository;
  final String jobId;
final Ref ref;
  JobDetailViewModel(this._repository, this.jobId, this.ref) : super(const AsyncValue.loading()) {
    fetchJobDetail();
  }

  Future<void> fetchJobDetail() async {
    state = const AsyncValue.loading();
    try {
      final job = await _repository.getJobDetail(jobId);
      state = AsyncValue.data(job);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
  Future<void> deleteJob() async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteJob(jobId);
      ref.invalidate(recruiterJobListViewModelProvider);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}