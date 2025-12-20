import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/jobs/models/job_model.dart';
import '../../../domain/jobs/repositories/job_repository.dart';
import '../../../domain/jobs/repositories/job_repository_impl.dart';
import '../../../domain/jobs/models/job_filter.dart';
// ViewModel này sẽ trả về AsyncValue<List<JobModel>>
class SeekerJobListViewModel extends StateNotifier<AsyncValue<List<JobModel>>> {
  final JobRepository _repo;
// Giữ trạng thái filter hiện tại
  JobFilter _currentFilter = const JobFilter();
  JobFilter get currentFilter => _currentFilter;
  SeekerJobListViewModel(this._repo) : super(const AsyncValue.loading()) {
    fetchJobs(); // Tự động tải khi khởi tạo
  }
// Hàm cập nhật filter và load lại dữ liệu
  void updateFilter(JobFilter newFilter) {
    _currentFilter = newFilter;
    fetchJobs();
  }

  Future<void> fetchJobs() async {
    try {
      state = const AsyncValue.loading();
      // Truyền filter xuống repository
      final jobs = await _repo.getJobs(filter: _currentFilter);
      state = AsyncValue.data(jobs);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
  
  // Sau này thêm hàm filterJobs(String query) ở đây...
  // 🆕 Thêm hàm cập nhật Search Query
  void updateSearchQuery(String query) {
    // Tự động set null nếu query rỗng để không lọc dư thừa
    final newQuery = query.isEmpty ? null : query; 
    
    // Cập nhật JobFilter với search query mới
    _currentFilter = _currentFilter.copyWith(searchQuery: newQuery);
    
    // Tải lại danh sách công việc ngay lập tức
    fetchJobs(); 
  }
}

final seekerJobListViewModelProvider = StateNotifierProvider.autoDispose<SeekerJobListViewModel, AsyncValue<List<JobModel>>>((ref) {
  final repo = ref.watch(jobRepositoryProvider);
  return SeekerJobListViewModel(repo);
});