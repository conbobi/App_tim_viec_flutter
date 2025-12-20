import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/session/auth_state_provider.dart';
import '../../../domain/applications/models/application_model.dart';
import '../../../domain/applications/repositories/apply_repository_impl.dart';

final seekerApplicationsViewModelProvider = StateNotifierProvider<SeekerApplicationsViewModel, AsyncValue<List<ApplicationModel>>>((ref) {
  final user = ref.watch(authStateProvider).user;
  return SeekerApplicationsViewModel(ref, user?.id);
});

class SeekerApplicationsViewModel extends StateNotifier<AsyncValue<List<ApplicationModel>>> {
  final Ref _ref;
  final String? _currentUserId;
  SeekerApplicationsViewModel(this._ref, this._currentUserId) : super(const AsyncValue.loading()) {
    fetchHistory();
  }

  Future<void> fetchHistory() async {
    state = const AsyncValue.loading();
    if (_currentUserId == null) {
      state = const AsyncValue.data([]); // Nếu chưa có user id, trả về danh sách rỗng
      return;
    }
    try {
      final user = _ref.read(authStateProvider).user;
      if (user != null) {
        final repo = _ref.read(applyRepositoryProvider);
        final list = await repo.getApplicationsForSeeker(_currentUserId!);
        state = AsyncValue.data(list);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}