import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/auth/input_field.dart';
import '../../../widgets/auth/auth_button.dart';

class LoginScreen extends StatelessWidget {
  final emailC = TextEditingController();
  final passC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: Text("Đăng nhập")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            InputField(controller: emailC, label: "Email"),
            InputField(controller: passC, label: "Mật khẩu", obscure: true),
            SizedBox(height: 10),
            if (provider.error != null)
              Text(provider.error!, style: TextStyle(color: Colors.red)),
            AuthButton(
              text: provider.isLoading ? "Đang xử lý..." : "Đăng nhập",
              onPressed: () {
                context.read<AuthProvider>().login(
                      emailC.text.trim(),
                      passC.text.trim(),
                    );
              },
            ),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, "/register"),
              child: Text("Chưa có tài khoản? Đăng ký"),
            ),
          ],
        ),
      ),
    );
  }
}
