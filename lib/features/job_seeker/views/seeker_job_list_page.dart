import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/seeker_job_list_viewmodel.dart';
import '../widgets/seeker_job_card.dart';
import '../widgets/seeker_job_filter.dart';
import '../../jobs/widgets/job_search_bar.dart';
class SeekerJobListPage extends ConsumerWidget {
  const SeekerJobListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lắng nghe state từ ViewModel
    final jobListState = ref.watch(seekerJobListViewModelProvider);
    final state = ref.watch(seekerJobListViewModelProvider);
    final vm = ref.read(seekerJobListViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tìm Kiếm Việc Làm"),
        // Hoặc dùng preferredSizeWidget nếu muốn AppBar cao hơn
        bottom: JobSearchBar( 
          onSearch: (query) {
            // 📞 Kết nối với ViewModel để cập nhật filter và fetch lại data
            vm.updateSearchQuery(query);
          },
        ),
      ),
      
      body: Column(
        children: [
          // 1. Bộ lọc
          const SizedBox(height: 10),
          const SeekerJobFilter(),
          // 2. Danh sách
          Expanded(
            child: jobListState.when(
              // Đang tải
              loading: () => const Center(child: CircularProgressIndicator()),
              
              // Có lỗi
              error: (err, stack) => Center(child: Text('Lỗi: $err')),
              
              // Có dữ liệu
              data: (jobs) {
                if (jobs.isEmpty) {
                  return const Center(child: Text("Chưa có bài đăng nào."));
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    // Kéo xuống để load lại
                    return ref.read(seekerJobListViewModelProvider.notifier).fetchJobs();
                  },
                  child: ListView.builder(
                    itemCount: jobs.length,
                    itemBuilder: (context, index) {
                      final job = jobs[index];
                      return SeekerJobCard(
                        job: job,
                        onTap: () {
                        // Dùng GoRouter để chuyển trang kèm ID
                            context.push('/jobs/detail/${job.id}');
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}