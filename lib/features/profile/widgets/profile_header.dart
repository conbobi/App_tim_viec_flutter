import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../domain/auth/models/user_model.dart';
import '../viewmodels/profile_viewmodel.dart';

class ProfileHeader extends ConsumerWidget {
  final UserModel user;
  const ProfileHeader({super.key, required this.user});

  // Hàm chọn ảnh từ thư viện
  Future<void> _pickImage(WidgetRef ref) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80, // Nén ảnh để tiết kiệm dung lượng
    );

    if (image != null) {
      await ref.read(profileViewModelProvider.notifier).updateAvatar(image.path);
    }
  }

  // Hàm hiển thị Dialog sửa thông tin nhanh
  void _showEditNameDialog(BuildContext context, WidgetRef ref) {
    final bool isRecruiter = user.role == UserRole.recruiter;
    // Nếu là NTD thì sửa Company Name, nếu là Seeker thì sửa Full Name
    final controller = TextEditingController(
      text: isRecruiter ? user.companyName : user.fullName,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isRecruiter ? "Sửa tên công ty" : "Sửa họ tên"),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: isRecruiter ? "Nhập tên công ty" : "Nhập họ và tên",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              if (isRecruiter) {
                ref.read(profileViewModelProvider.notifier).updateInfo(company: controller.text);
              } else {
                ref.read(profileViewModelProvider.notifier).updateInfo(name: controller.text);
              }
              Navigator.pop(context);
            },
            child: const Text("Lưu"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        const SizedBox(height: 20),
        // --- PHẦN ẢNH ĐẠI DIỆN ---
        GestureDetector(
          onTap: () => _pickImage(ref),
          child: Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[300],
                // Lưu ý: user.avatar là đường dẫn file cục bộ nên dùng FileImage
                backgroundImage: user.avatar != null 
                    ? FileImage(File(user.avatar!)) as ImageProvider
                    : null,
                child: user.avatar == null 
                    ? const Icon(Icons.person, size: 50, color: Colors.white) 
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 15),

        // --- PHẦN TÊN (Bấm vào để sửa) ---
        GestureDetector(
          onTap: () => _showEditNameDialog(context, ref),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                user.role == UserRole.recruiter 
                    ? (user.companyName ?? "Công ty chưa cập nhật") 
                    : (user.fullName ?? "Chưa cập nhật tên"),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.edit, size: 18, color: Colors.grey),
            ],
          ),
        ),

        Text(user.email, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}