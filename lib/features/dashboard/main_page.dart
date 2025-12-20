import 'package:flutter/material.dart';
import '../job_seeker/views/seeker_job_list_page.dart';
import '../profile/views/profile_page.dart';
import '../applications/views/seeker_application_history_page.dart';
import '../chat/views/chat_list_page.dart'; // 1. Import trang Chat mới
import 'package:google_fonts/google_fonts.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;
  
  final List<Widget> _pages = [
    const SeekerJobListPage(),
    const SeekerApplicationHistoryPage(),
    const ChatListPage(), // 2. Thêm vào danh sách trang (Tab index 2)
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack( // 3. Khuyên dùng IndexedStack để giữ trạng thái trang
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed, // Giúp hiển thị đẹp khi có > 3 items
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.work_outline), activeIcon: Icon(Icons.work), label: "Việc làm"),
          BottomNavigationBarItem(icon: Icon(Icons.description_outlined), activeIcon: Icon(Icons.description), label: "Hồ sơ"),
          BottomNavigationBarItem(icon: Icon(Icons.chat_outlined), activeIcon: Icon(Icons.chat), label: "Tin nhắn"), // 4. Tab mới
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: "Cài đặt"),
        ],
      ),
    );
  }
}