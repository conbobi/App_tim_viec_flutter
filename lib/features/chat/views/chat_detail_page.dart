// lib/features/chat/views/chat_detail_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/session/auth_state_provider.dart';
import '../viewmodels/chat_viewmodel.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input_field.dart';
import 'package:google_fonts/google_fonts.dart';

class ChatDetailPage extends ConsumerStatefulWidget {
  final String conversationId;
  const ChatDetailPage({super.key, required this.conversationId});

  @override
  ConsumerState<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends ConsumerState<ChatDetailPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _onSend() {
    if (_messageController.text.trim().isEmpty) return;
    
    ref.read(chatViewModelProvider).sendMessage(
      widget.conversationId,
      _messageController.text.trim(),
    );
    _messageController.clear();
    
    // Tự động cuộn xuống cuối khi gửi
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(messagesProvider(widget.conversationId));
    final currentUserId = ref.watch(authStateProvider).user?.id;

    return Scaffold(
      backgroundColor: Colors.grey[50], // Màu nền nhẹ cho toàn trang
      appBar: AppBar(
        title: const Text("Chi tiết hội thoại"),
        elevation: 1,
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) => ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(vertical: 16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  return MessageBubble(
                    message: msg,
                    isMe: msg.senderId == currentUserId,
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text("Lỗi: $err")),
            ),
          ),
          ChatInputField(
            controller: _messageController,
            onSend: _onSend,
          ),
        ],
      ),
    );
  }
}