import 'package:app_tim_viec_flutter/domain/chat/models/conversation_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Import các thành phần trong project của bạn
import '../../../app/session/auth_state_provider.dart';
import '../../../domain/chat/models/message_model.dart';
import '../../../domain/chat/repositories/chat_repository_impl.dart'; // Để lấy chatRepositoryProvider
import '../../../domain/chat/repositories/chat_repository.dart';
import '../../../domain/jobs/models/job_model.dart';
//thêm một FutureProvider để lấy danh sách các cuộc hội thoại của người dùng
final myConversationsProvider = FutureProvider<List<ConversationModel>>((ref) async {
  final user = ref.watch(authStateProvider).user;
  if (user == null) return [];
  
  final repo = ref.watch(chatRepositoryProvider);
  return await repo.getMyConversations(user.id);
});
final chatViewModelProvider = Provider((ref) => ChatViewModel(ref));
// Provider để lấy danh sách tin nhắn theo conversationId
final messagesProvider = FutureProvider.family<List<MessageModel>, String>((ref, conversationId) {
  final repo = ref.watch(chatRepositoryProvider);
  // Gọi hàm lấy tin nhắn từ repository
  return (repo as ChatRepositoryImpl).getMessagesByConversation(conversationId);
});
class ChatViewModel {
  final Ref _ref;
  ChatViewModel(this._ref);
// Hàm gửi tin nhắn
  Future<void> sendMessage(String conversationId, String content) async {
    if (content.trim().isEmpty) return;

    final currentUser = _ref.read(authStateProvider).user;
    if (currentUser == null) return;

    final repo = _ref.read(chatRepositoryProvider);
    final newMessage = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Hoặc dùng Uuid
      conversationId: conversationId,
      senderId: currentUser.id,
      content: content,
      messageType: 'text',
      createdAt: DateTime.now(),
    );

    await repo.sendMessage(newMessage);
    
    // Refresh lại danh sách tin nhắn sau khi gửi
    _ref.invalidate(messagesProvider(conversationId));
  }

  // lib/features/chat/viewmodels/chat_viewmodel.dart

      Future<void> contactRecruiter(BuildContext context, JobModel job) async {
        final seekerId = _ref.read(authStateProvider).user?.id;
        
        if (seekerId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Vui lòng đăng nhập để nhắn tin")),
          );
          return;
        }

        final repo = _ref.read(chatRepositoryProvider);
        
        try {
          // 1. Lấy hoặc tạo Conversation ID từ SQLite
          final conversationId = await repo.getOrCreateConversation(
            jobId: job.id!,
            seekerId: seekerId,
            recruiterId: job.recruiterId,
          );

          // 2. SỬ DỤNG GO_ROUTER ĐỂ CHUYỂN TRANG
          // Lưu ý: Đảm bảo bạn đã import 'package:go_router/go_router.dart';
          if (context.mounted) {
            context.push('/chat/$conversationId');
          }
          
        } catch (e) {
          print("Lỗi khi tạo hội thoại: $e");
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Không thể kết nối với nhà tuyển dụng: $e")),
            );
          }
        }
      }
}