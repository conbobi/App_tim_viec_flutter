import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/session/auth_state_provider.dart';
import '../../../domain/applications/models/application_model.dart';
import '../../../domain/applications/repositories/apply_repository_impl.dart';

final recruiterApplicationsViewModelProvider = 
    StateNotifierProvider.autoDispose<RecruiterApplicationsViewModel, AsyncValue<List<ApplicationModel>>>((ref) {
  final repo = ref.watch(applyRepositoryProvider);
  final recruiterId = ref.watch(authStateProvider).user?.id;
  return RecruiterApplicationsViewModel(repo, recruiterId);
});

class RecruiterApplicationsViewModel extends StateNotifier<AsyncValue<List<ApplicationModel>>> {
  final dynamic _repo; // ApplyRepository
  final String? _recruiterId;

  RecruiterApplicationsViewModel(this._repo, this._recruiterId) : super(const AsyncValue.loading()) {
    fetchApplications();
  }
// Thêm hàm updateStatus vào class RecruiterApplicationsViewModel
Future<void> updateStatus(String applicationId, String newStatus) async {
  try {
    // 1. Cập nhật dưới DB
    await _repo.updateApplicationStatus(applicationId, newStatus);
    
    // 2. Refresh lại danh sách hiển thị
    await fetchApplications(); 
  } catch (e, st) {
    state = AsyncValue.error(e, st);
  }
}
  Future<void> fetchApplications() async {
    if (_recruiterId == null) {
      state = const AsyncValue.data([]);
      return;
    }
    
    state = const AsyncValue.loading();
    try {
      // Gọi hàm lấy hồ sơ theo recruiterId từ repository
      final results = await _repo.getApplicationsForRecruiter(_recruiterId!);
      state = AsyncValue.data(results);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}