import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/auth/models/user_model.dart';
import '../viewmodels/profile_viewmodel.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_info_list.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hồ sơ cá nhân"),
        centerTitle: true,
        actions: [
          profileState.when(
            data: (user) => user != null
                ? IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _showEditDialog(context, ref, user),
                  )
                : const SizedBox(),
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
          ),
        ],
      ),
      body: profileState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Lỗi: $e")),
        data: (user) {
          if (user == null) return const Center(child: Text("Không tìm thấy thông tin"));

          return SingleChildScrollView(
            child: Column(
              children: [
                ProfileHeader(user: user),
                const SizedBox(height: 20),
                ProfileInfoList(user: user),
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    // ✅ CẬP NHẬT: Gọi hàm xác nhận thay vì logout trực tiếp
                    onPressed: () => _confirmLogout(context, ref),
                    child: const Text("Đăng xuất", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // --- HÀM HELPER 1: XÁC NHẬN ĐĂNG XUẤT ---
  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Đăng xuất"),
        content: const Text("Bạn có chắc chắn muốn thoát khỏi ứng dụng?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: const Text("Hủy")
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context); // Đóng dialog
              // Gọi logic logout từ ViewModel
              ref.read(profileViewModelProvider.notifier).logout();
            },
            child: const Text("Đăng xuất", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- HÀM HELPER 2: CHỈNH SỬA HỒ SƠ ---
  void _showEditDialog(BuildContext context, WidgetRef ref, UserModel user) {
    final nameController = TextEditingController(text: user.fullName);
    final companyController = TextEditingController(text: user.companyName);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Chỉnh sửa hồ sơ"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Họ và tên"),
            ),
            if (user.role == UserRole.recruiter)
              TextField(
                controller: companyController,
                decoration: const InputDecoration(labelText: "Tên công ty"),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(profileViewModelProvider.notifier).updateInfo(
                    name: nameController.text,
                    company: companyController.text,
                  );
              Navigator.pop(context);
            },
            child: const Text("Lưu"),
          ),
        ],
      ),
    );
  }
}