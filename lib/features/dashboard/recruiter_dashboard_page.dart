// File: lib/features/dashboard/recruiter_dashboard_page.dart
import 'package:app_tim_viec_flutter/features/chat/views/chat_list_page.dart';
import 'package:google_fonts/google_fonts.dart';
import '../jobs/views/job_list_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/applications/views/recruiter_application_list_page.dart'; // Sẽ tạo ở bước 3
import '../../features/profile/views/profile_page.dart'; // Giả định bạn có trang profile
class RecruiterDashboardPage extends StatefulWidget {
  const RecruiterDashboardPage({super.key});

  @override
  State<RecruiterDashboardPage> createState() => _RecruiterDashboardPageState();
}

class _RecruiterDashboardPageState extends State<RecruiterDashboardPage> {
  int _selectedIndex = 0;

        // Danh sách các trang cho Nhà tuyển dụng
          final List<Widget> _pages = [
            const RecruiterJobListPage(),         // Tab 0: Quản lý bài đăng
            const RecruiterApplicationListPage(),  // Tab 1: Hồ sơ ứng viên ứng tuyển
            const ChatListPage(),                  // Tab 2: Tin nhắn với ứng viên (MỚI)
            const ProfilePage(),                   // Tab 3: Hồ sơ công ty
          ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.work),
            label: 'Bài đăng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description),
            label: 'Hồ sơ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_outlined),
            activeIcon: Icon(Icons.chat),
            label: 'Tin nhắn',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Ứng viên',
          ),
        ],
      ),
    );
  }
}