import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../../../app/session/auth_state_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatListPage extends ConsumerWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationsAsync = ref.watch(myConversationsProvider);
    final currentUserId = ref.watch(authStateProvider).user?.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tin nhắn"),
        centerTitle: true,
      ),
      body: conversationsAsync.when(
        data: (conversations) {
          if (conversations.isEmpty) {
            return const Center(child: Text("Chưa có cuộc hội thoại nào."));
          }
          return ListView.separated(
            itemCount: conversations.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final chat = conversations[index];
              final user = ref.watch(authStateProvider).user;
              
              // Xác định vai trò của người dùng hiện tại
              final bool isRecruiter = user?.role == 'recruiter'; 
              
              // Tiêu đề: Luôn hiện tên Job cho rõ ràng
              final String jobTitle = chat.jobTitle ?? "Công việc không xác định";
              
              // Phụ đề (Subtitle): Hiển thị tùy theo vai trò
              final String subtitle = isRecruiter 
                  ? "Ứng viên: ${chat.seekerId.substring(0, 8)}..." // Thực tế nên hiện tên ứng viên
                  : "Nhà tuyển dụng: ${chat.recruiterId.substring(0, 8)}...";

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: isRecruiter ? Colors.orange.shade100 : Colors.blue.shade100,
                  child: Icon(
                    isRecruiter ? Icons.person : Icons.business,
                    color: isRecruiter ? Colors.orange : Colors.blue,
                  ),
                ),
                title: Text(
                  jobTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(subtitle),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatTime(chat.lastMessageAt ?? chat.createdAt),
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                  ],
                ),
                onTap: () => context.push('/chat/${chat.id}'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Lỗi: $err")),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return "${time.hour}:${time.minute.toString().padLeft(2, '0')}";
  }
}