import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../widgets/auth/input_field.dart';
import '../../../widgets/auth/auth_button.dart';

class RegisterScreen extends StatelessWidget {
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final roleC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: Text("Đăng ký")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            InputField(controller: emailC, label: "Email"),
            InputField(controller: passC, label: "Mật khẩu", obscure: true),
            InputField(controller: roleC, label: "Loại tài khoản (candidate/employer)"),
            SizedBox(height: 10),
            AuthButton(
              text: "Tạo tài khoản",
              onPressed: () async {
                final err = await provider.register(
                  emailC.text.trim(),
                  passC.text.trim(),
                  roleC.text.trim(),
                );

                if (err == null) {
                  Navigator.pushNamed(context, "/login");
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(err)),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
