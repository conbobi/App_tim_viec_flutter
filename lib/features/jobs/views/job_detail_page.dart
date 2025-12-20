import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/job_detail_viewmodel.dart';
import '../widgets/job_detail_content.dart';
import 'package:go_router/go_router.dart';
import '../widgets/job_detail_content.dart';
import '../widgets/job_detail_header_image.dart';
class JobDetailPage extends ConsumerWidget {
  final String jobId;

  const JobDetailPage({super.key, required this.jobId});

  void _onDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc chắn muốn xóa bài đăng này không?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Hủy")),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Xóa", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

        if (confirmed == true) {
          // CÁCH SỬA: Truyền (jobId) vào provider trước khi gọi .notifier
          await ref.read(jobDetailViewModelProvider(jobId).notifier).deleteJob();
          
          // Dòng dưới đây bị thừa và sai cú pháp, hãy XÓA NÓ:
          // await ref.read(jobDetailViewModelProvider.notifier).deleteJob(jobId); 

          if (context.mounted) context.pop(); 
        }
          }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(jobDetailViewModelProvider(jobId));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý bài đăng"),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/jobs/edit/$jobId'), // Điều hướng sang trang sửa
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _onDelete(context, ref),
          ),
        ],
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Lỗi: $e")),
        data: (job) {
          if (job == null) return const Center(child: Text("Không tìm thấy công việc"));
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                JobDetailHeaderImage(images: job.images), // Hiển thị ảnh ở đây
                JobDetailContent(job: job),
              ],
            ),
          );
        },
      ),
    );
  }
}