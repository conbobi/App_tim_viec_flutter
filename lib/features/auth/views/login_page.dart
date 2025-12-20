import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
// Import ViewModel vừa tạo ở bước 2
import '../viewmodels/auth_viewmodel.dart';
class LoginPage extends ConsumerWidget {
  LoginPage({super.key});

  final email = TextEditingController();
  final pass = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. LẮNG NGHE STATE (Để vẽ UI: loading, error text)
    // Khi state thay đổi, hàm build chạy lại
    final loginState = ref.watch(authViewModelProvider);

    // 2. LẤY NOTIFIER (Để gọi hàm: login)
    // Dùng read để không rebuild widget khi không cần thiết
    final loginViewModel = ref.read(authViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text("Đăng nhập")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: email,
              decoration: const InputDecoration(labelText: "Email (admin)"),
            ),
            TextField(
              controller: pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password (123)"),
            ),
            const SizedBox(height: 20),
            
            // Hiển thị lỗi nếu có
            if (loginState.error != null)
              Text(
                loginState.error!,
                style: const TextStyle(color: Colors.red),
              ),

            const SizedBox(height: 20),

            // Nút đăng nhập
            loginState.isLoading
                ? const CircularProgressIndicator() // Nếu đang load thì hiện vòng xoay
                : ElevatedButton(
                    onPressed: () async {
                      // Gọi hàm login từ ViewModel
                      final success = await loginViewModel.login(
                        email.text,
                        pass.text,
                      );
                      
                      // Lưu ý: Không cần context.go('/dashboard') ở đây
                      // Vì authStateProvider thay đổi sẽ kích hoạt GoRouter redirect tự động!
                    },
                    child: const Text("Login"),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Chưa có tài khoản?"),
                      TextButton(
                        onPressed: () {
                          context.go('/register');
                        },
                        child: const Text(
                          "Đăng ký ngay",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                        ],
                  ),
          ],
        ),
      ),
    );
  }
}