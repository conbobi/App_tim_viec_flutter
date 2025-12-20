import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/seeker_job_detail_viewmodel.dart';
import '../widgets/job_detail_section.dart'; // Widget vừa tạo
import '../widgets/job_info_tag.dart';       // Widget vừa tạo
import '../../applications/widgets/apply_job_modal.dart';
import '../../chat/viewmodels/chat_viewmodel.dart';
import 'dart:io';
class SeekerJobDetailPage extends ConsumerWidget {
  final String jobId; // Nhận ID từ router

  const SeekerJobDetailPage({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Gọi provider với tham số family (jobId)
    final jobState = ref.watch(seekerJobDetailViewModelProvider(jobId));
    final state = ref.watch(seekerJobDetailViewModelProvider(jobId));
    final chatVM = ref.read(chatViewModelProvider);
    // 🎯 ĐỊNH NGHĨA HÀM _showApplyModal NGAY TRONG BUILD METHOD
    void _showApplyModal(BuildContext context, job) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (_) => ApplyJobModal(job: job),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text("Chi tiết công việc")),
      body: jobState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Lỗi: $err")),
        data: (job) {
          if (job == null) return const Center(child: Text("Công việc không tồn tại"));

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Ảnh bìa (nếu có)
                      if (job.images.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(job.images.first),
                            width: double.infinity,
                            height: 200,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              height: 200,
                              color: Colors.grey[200],
                              child: const Icon(Icons.image_not_supported),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),

                      // 2. Tiêu đề & Thông tin cơ bản
                      Text(job.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      
                      Row(
                        children: [
                            JobInfoTag(
                              icon: Icons.calendar_today, 
                              text: "Hạn: ${job.deadline.day}/${job.deadline.month}"
                            ),
                            InkWell(
                              onTap: () => chatVM.contactRecruiter(context, job), // Gọi ViewModel chat
                              child: const JobInfoTag(
                                icon: Icons.chat_bubble_outline, // Đổi icon sang Chat
                                text: "Liên hệ ngay", 
                                color: Colors.blue
                              ),
                            ),
                          ],
                      ),
                      const Divider(height: 30),

                      // 3. Các mục chi tiết (Dùng Widget đã tách)
                      JobDetailSection(title: "Mô tả công việc", content: job.description, icon: Icons.description),
                      JobDetailSection(title: "Yêu cầu", content: job.requirements, icon: Icons.assignment_ind),
                      JobDetailSection(title: "Quyền lợi", content: job.benefits, icon: Icons.card_giftcard),
                      JobDetailSection(title: "Mức lương", content: job.salary, icon: Icons.money),
                      // 4. Thông tin liên hệ
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(8)),
                        child: Row(
                          children: [
                            const Icon(Icons.email, color: Colors.blue),
                            const SizedBox(width: 10),
                            Expanded(child: Text(job.contactEmail, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
              
            ],
          );
        },
      ),
      bottomNavigationBar: state.when(
        loading: () => const SizedBox(height: 56, child: Center(child: CircularProgressIndicator())),
        error: (_, __) => const SizedBox.shrink(),
        data: (job) {
          if (job == null) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () => _showApplyModal(context, job),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Ứng Tuyển Ngay'),
            ),
          );
        },
      ),
    );
  }
}