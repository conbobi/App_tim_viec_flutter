import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/job_post_viewmodel.dart';
import 'dart:io'; // Để dùng kiểu File
import '../../../core/widgets/image_picker_field.dart'; // Để dùng Widget ImagePickerFields
class JobPostPage extends ConsumerStatefulWidget {
  const JobPostPage({super.key});

  @override
  ConsumerState<JobPostPage> createState() => _JobPostPageState();
}

class _JobPostPageState extends ConsumerState<JobPostPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _reqController = TextEditingController();
  final _benefitController = TextEditingController();
  final _emailController = TextEditingController();
  List<File> _selectedFiles = [];
  // Mặc định hạn nộp là 7 ngày sau
  DateTime _deadline = DateTime.now().add(const Duration(days: 7));

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobPostViewModelProvider);
    final vm = ref.read(jobPostViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text("Đăng Tin Tuyển Dụng Mới")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: "Tiêu đề công việc")),
            const SizedBox(height: 10),
            TextField(controller: _descController, decoration: const InputDecoration(labelText: "Mô tả công việc"), maxLines: 3),
            const SizedBox(height: 10),
            TextField(controller: _reqController, decoration: const InputDecoration(labelText: "Yêu cầu ứng viên"), maxLines: 3),
            const SizedBox(height: 10),
            TextField(controller: _benefitController, decoration: const InputDecoration(labelText: "Quyền lợi"), maxLines: 2),
            const SizedBox(height: 10),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Email liên hệ")),
            const SizedBox(height: 20),
                            // --- THÊM ĐOẠN NÀY VÀO nút chọn ảnh ---
                ImagePickerField(
                  onImagesChanged: (files) {
                    // Không cần setState vì ImagePickerField đã tự quản lý UI
                    // Chỉ cần lưu lại giá trị vào biến local để tí nữa gửi đi
                    _selectedFiles = files; 
                  },
                ),
                const SizedBox(height: 20),
                // --------------------------
            // Chọn ngày hết hạn
            Row(
              children: [
                const Text("Hạn nộp hồ sơ: "),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _deadline,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => _deadline = picked);
                  },
                  child: Text("${_deadline.day}/${_deadline.month}/${_deadline.year}"),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            if (state.error != null) Text(state.error!, style: const TextStyle(color: Colors.red)),
            
            SizedBox(
              width: double.infinity,
              child: state.isLoading 
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: () async {
                      final success = await vm.postJob(
                        title: _titleController.text,
                        description: _descController.text,
                        requirements: _reqController.text,
                        benefits: _benefitController.text,
                        email: _emailController.text,
                        deadline: _deadline,
                        imageFiles: _selectedFiles, // Truyền danh sách file ảnh vào đây
                      );
                      
                      if (success && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đăng tin thành công!")));
                        context.pop(); // Quay về dashboard
                      }
                    },
                    child: const Text("ĐĂNG TIN NGAY"),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}