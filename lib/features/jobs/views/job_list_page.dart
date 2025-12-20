// features/jobs/views/job_list_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/job_list_viewmodel.dart';
import '../widgets/job_card_item.dart'; // Giả sử JobCardItem là card của Recruiter
import 'package:go_router/go_router.dart';
// 🆕 Widget hiển thị danh sách bài đăng theo UID
class RecruiterJobListPage extends ConsumerWidget {
  const RecruiterJobListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ⚠️ Dùng provider mới cho Recruiter
    final state = ref.watch(recruiterJobListViewModelProvider); 

    return Scaffold(
      appBar: AppBar(
        title: const Text("Bài Đăng Của Tôi"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/jobs/post'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(recruiterJobListViewModelProvider.notifier).fetchRecruiterJobs(),
          ),
        ],
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text("Lỗi tải bài đăng: $e")),
        data: (jobs) {
          if (jobs.isEmpty) {
            return const Center(child: Text("Bạn chưa có bài đăng nào."));
          }
          return ListView.builder(
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];
              // Giả sử JobCardItem dùng cho Recruiter (có thể thêm nút Edit/Delete)
              return JobCardItem(job: job); 
            },
          );
        },
      ),
    );
  }
}