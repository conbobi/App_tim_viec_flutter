// File: lib/features/dashboard/recruiter_dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RecruiterDashboardPage extends StatelessWidget {
  const RecruiterDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nhà Tuyển Dụng"),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Chào mừng Nhà tuyển dụng!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                // Ở đây 'context' đã có sẵn từ hàm build
                context.push('/jobs/post');
              },
              icon: const Icon(Icons.add),
              label: const Text("Đăng Tin Mới"),
            )
          ],
        ),
      ),
    );
  }
}