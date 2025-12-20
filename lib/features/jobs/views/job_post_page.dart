import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/job_detail_viewmodel.dart';
import '../viewmodels/job_post_viewmodel.dart';
import 'dart:io'; // Để dùng kiểu File
import '../../../core/widgets/image_picker_field.dart'; // Để dùng Widget ImagePickerFields
class JobPostPage extends ConsumerStatefulWidget {
  const JobPostPage({super.key,this.jobId,this.isEditing = false,});
  final String? jobId;    // Thêm dòng này
  final bool isEditing;   // Thêm dòng này
  @override
  ConsumerState<JobPostPage> createState() => _JobPostPageState();
}

class _JobPostPageState extends ConsumerState<JobPostPage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _reqController = TextEditingController();
  final _benefitController = TextEditingController();
  final _emailController = TextEditingController();
  final _salaryController = TextEditingController();
  final _locationController = TextEditingController();

  List<File> _selectedFiles = [];
  // Mặc định hạn nộp là 7 ngày sau
  DateTime _deadline = DateTime.now().add(const Duration(days: 7));
@override
  void initState() {
    super.initState();
    // Nếu là chế độ chỉnh sửa, thực hiện điền dữ liệu
    if (widget.isEditing && widget.jobId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadJobData();
      });
    }
  }

  //load
  void _loadJobData() async {
    // 1. Phải dùng jobDetailViewModelProvider vì nó có .family để truyền ID
    // 2. Phải dùng đúng Provider quản lý dữ liệu chi tiết bài đăng
    final jobState = ref.read(jobDetailViewModelProvider(widget.jobId!));
    
    // Kiểm tra và đổ dữ liệu vào controller
    jobState.whenData((job) {
      if (job != null) {
        _titleController.text = job.title;
        _descController.text = job.description;
        _reqController.text = job.requirements;
        _benefitController.text = job.benefits;
        _emailController.text = job.contactEmail;
        _salaryController.text = job.salary;
        _locationController.text = job.location;
        setState(() {
          _deadline = job.deadline;
        });
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobPostViewModelProvider);
    final vm = ref.read(jobPostViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? "Chỉnh sửa tin tuyển dụng" : "Đăng Tin Tuyển Dụng Mới"),
            ) ,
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
            TextField(controller: _salaryController, decoration: const InputDecoration(labelText: "Mức lương (VD: 10-15 triệu)")),
            const SizedBox(height: 10),
            TextField(controller: _locationController, decoration: const InputDecoration(labelText: "Địa điểm làm việc")),
            const SizedBox(height: 10),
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
                    bool success;
    
              if (widget.isEditing) {
                // LOGIC CẬP NHẬT
                success = await vm.updateJob(
                  jobId: widget.jobId!, // Phải có ID khi update
                  title: _titleController.text,
                  description: _descController.text,
                  requirements: _reqController.text,
                  benefits: _benefitController.text,
                  email: _emailController.text,
                  deadline: _deadline,
                  salary: _salaryController.text,
                  location: _locationController.text,
                  imageFiles: _selectedFiles,
                );
              } else {
                // LOGIC ĐĂNG MỚI
                success = await vm.postJob(
                  title: _titleController.text,
                  description: _descController.text,
                  requirements: _reqController.text,
                  benefits: _benefitController.text,
                  email: _emailController.text,
                  deadline: _deadline,
                  salary: _salaryController.text,
                  location: _locationController.text,
                  imageFiles: _selectedFiles,
                );
              }
                      
                      if (success && mounted) {
                        final message = widget.isEditing ? "Cập nhật thành công!" : "Đăng tin thành công!";
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                        context.pop(); // Quay về dashboard
                      }
                    },
                    child: Text(widget.isEditing ? "LƯU THAY ĐỔI" : "ĐĂNG TIN NGAY"),
                  ),
            ),
          ],
        ),
      ),
    );
  }
  
}