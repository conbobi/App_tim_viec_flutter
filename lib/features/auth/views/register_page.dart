import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/auth/models/user_model.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'package:google_fonts/google_fonts.dart';

// Chuyển sang Stateful để quản lý TextEditingController và Tab đang chọn
class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  // Biến theo dõi vai trò đang chọn (Mặc định là Người tìm việc)
  UserRole _selectedRole = UserRole.candidate;

  // Controllers cho form
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _nameController = TextEditingController();
  
  // Controllers riêng cho Nhà tuyển dụng
  final _companyController = TextEditingController();
  final _taxController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    _nameController.dispose();
    _companyController.dispose();
    _taxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Lắng nghe state loading/error từ ViewModel
    final authState = ref.watch(authViewModelProvider);
    final authViewModel = ref.read(authViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text("Đăng Ký Tài Khoản")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. NÚT CHUYỂN ĐỔI VAI TRÒ (Switch Role)
            // Bạn có thể dùng SegmentedButton hoặc Row 2 nút
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildRoleButton(
                      "Người tìm việc",
                      UserRole.candidate,
                    ),
                  ),
                  Expanded(
                    child: _buildRoleButton(
                      "Nhà tuyển dụng",
                      UserRole.recruiter,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),

            // 2. CÁC TRƯỜNG CHUNG (Ai cũng phải nhập)
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Họ và tên",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _passController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Mật khẩu",
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // 3. CÁC TRƯỜNG RIÊNG (Chỉ hiện khi chọn Nhà tuyển dụng)
            if (_selectedRole == UserRole.recruiter) ...[
              const Divider(),
              const Text("Thông tin doanh nghiệp", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextField(
                controller: _companyController,
                decoration: const InputDecoration(
                  labelText: "Tên công ty",
                  prefixIcon: Icon(Icons.business),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _taxController,
                decoration: const InputDecoration(
                  labelText: "Mã số thuế",
                  prefixIcon: Icon(Icons.receipt),
                  border: OutlineInputBorder(),
                ),
              ),
            ],

            const SizedBox(height: 25),

            // 4. HIỆN LỖI NẾU CÓ
            if (authState.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  authState.error!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),

            // 5. NÚT ĐĂNG KÝ
            SizedBox(
              width: double.infinity,
              height: 50,
              child: authState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: () {
                        // Gọi hàm register trong ViewModel
                        authViewModel.register(
                          email: _emailController.text,
                          pass: _passController.text,
                          fullName: _nameController.text,
                          role: _selectedRole,
                          // Nếu là recruiter thì mới gửi thông tin công ty
                          companyName: _selectedRole == UserRole.recruiter 
                              ? _companyController.text : null,
                          taxCode: _selectedRole == UserRole.recruiter 
                              ? _taxController.text : null,
                        );
                        // Lưu ý: Không cần context.go() vì Router tự nghe Session change
                      },
                      child: Text(
                        _selectedRole == UserRole.candidate
                            ? "Đăng ký Tìm Việc"
                            : "Đăng ký Tuyển Dụng",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
            ),

            const SizedBox(height: 20),
            TextButton(
              onPressed: () => context.go('/login'),
              child: const Text("Đã có tài khoản? Đăng nhập ngay"),
            ),
          ],
        ),
      ),
    );
  }

  // Helper để vẽ nút chọn role
  Widget _buildRoleButton(String title, UserRole role) {
    final isSelected = _selectedRole == role;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedRole = role;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black54,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}