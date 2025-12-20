import '../models/conversation_model.dart';
import '../models/message_model.dart';

abstract class ChatRepository {
  Future<String> getOrCreateConversation({
    required String jobId,
    required String seekerId,
    required String recruiterId,
  });
  
  Future<void> sendMessage(MessageModel message);
  Stream<List<MessageModel>> getMessagesStream(String conversationId);
  Future<List<ConversationModel>> getMyConversations(String userId);
  Future<List<MessageModel>> getMessagesByConversation(String conversationId);
}