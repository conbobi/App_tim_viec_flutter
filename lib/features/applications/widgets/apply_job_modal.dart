// features/applications/widgets/apply_job_modal.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../../domain/jobs/models/job_model.dart';
import '../viewmodels/application_viewmodel.dart';

class ApplyJobModal extends ConsumerStatefulWidget {
  final JobModel job;
  const ApplyJobModal({super.key, required this.job});

  @override
  ConsumerState<ApplyJobModal> createState() => _ApplyJobModalState();
}

class _ApplyJobModalState extends ConsumerState<ApplyJobModal> {
  String? _filePath;
  String? _fileName;
  String _applicationTitle = '';
  bool _isLoading = false;

  // Chọn file CV (chỉ PDF)
  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      setState(() {
        _filePath = result.files.single.path;
        _fileName = result.files.single.name;
        // Gán tiêu đề mặc định là tên file nếu người dùng không nhập
        if (_applicationTitle.isEmpty) {
          _applicationTitle = _fileName?.replaceAll('.pdf', '') ?? widget.job.title;
        }
      });
    }
  }

  // Nộp hồ sơ
  Future<void> _submitApplication() async {
    if (_filePath == null || _applicationTitle.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn file CV và nhập tiêu đề.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final vm = ref.read(applicationViewModelProvider);
    
    final success = await vm.applyForJob(
      job: widget.job,
      filePath: _filePath!,
      applicationTitle: _applicationTitle,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      Navigator.of(context).pop(); // Đóng modal

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🎉 Nộp hồ sơ thành công! Đang chờ nhà tuyển dụng duyệt.')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('💔 Nộp hồ sơ thất bại. Vui lòng thử lại.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 16,
        right: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ứng Tuyển: ${widget.job.title}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Divider(),
          
          // Input Tiêu đề CV
          TextField(
            onChanged: (value) => _applicationTitle = value,
            decoration: const InputDecoration(
              labelText: 'Tiêu đề CV (Ví dụ: CV Nguyễn Văn A - Lập trình viên)',
              hintText: 'Nhập tiêu đề hồ sơ',
            ),
          ),
          const SizedBox(height: 20),

          // Nút chọn file CV
          OutlinedButton.icon(
            onPressed: _pickFile,
            icon: const Icon(Icons.picture_as_pdf),
            label: Text(_fileName ?? 'Chọn File CV (.pdf)'),
          ),

          // Hiển thị tên file đã chọn
          if (_filePath != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                'Đã chọn: $_fileName',
                style: const TextStyle(color: Colors.green),
              ),
            ),
          
          const SizedBox(height: 30),

          // Nút Nộp hồ sơ
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _submitApplication,
              icon: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(_isLoading ? 'Đang nộp...' : 'Nộp Hồ Sơ Ngay'),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}