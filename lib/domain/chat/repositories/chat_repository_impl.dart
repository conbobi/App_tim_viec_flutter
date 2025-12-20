import 'dart:async';
import 'package:uuid/uuid.dart'; // Bạn cần thêm uuid vào pubspec.yaml
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/sqlite_service.dart';
import '../models/conversation_model.dart';
import '../models/message_model.dart';
import 'chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  final SQLiteService _dbService;

  ChatRepositoryImpl(this._dbService);

@override
Future<List<MessageModel>> getMessagesByConversation(String conversationId) async {
  final results = await _dbService.query(
    'messages',
    where: 'conversation_id = ?',
    whereArgs: [conversationId],
    orderBy: 'created_at ASC', // Sắp xếp tin nhắn cũ trên, mới dưới
  );
  return results.map((e) => MessageModel.fromSqlite(e)).toList();
}

  @override
  Future<String> getOrCreateConversation({
    required String jobId,
    required String seekerId,
    required String recruiterId,
  }) async {
    // 1. Kiểm tra xem cuộc hội thoại đã tồn tại chưa
    final results = await _dbService.query(
      'conversations',
      where: 'job_id = ? AND seeker_id = ? AND recruiter_id = ?',
      whereArgs: [jobId, seekerId, recruiterId],
    );

    if (results.isNotEmpty) {
      return results.first['id'] as String;
    }

    // 2. Nếu chưa có, tạo mới
    final newId = const Uuid().v4();
    final now = DateTime.now().millisecondsSinceEpoch;

    await _dbService.insert('conversations', {
      'id': newId,
      'job_id': jobId,
      'seeker_id': seekerId,
      'recruiter_id': recruiterId,
      'created_at': now,
      'last_message_at': now,
    });

    return newId;
  }

  @override
  Future<void> sendMessage(MessageModel message) async {
    await _dbService.insert('messages', message.toSqlite());
    // Cập nhật thời gian tin nhắn cuối cùng cho hội thoại
    await _dbService.update(
      'conversations',
      {'last_message_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [message.conversationId],
    );
  }

  @override
  Stream<List<MessageModel>> getMessagesStream(String conversationId) {
    // Vì dùng SQLite thuần, để làm Stream "real-time" bạn cần một giải pháp khác, 
    // tạm thời dùng Future để lấy dữ liệu.
    return Stream.fromFuture(_getMessages(conversationId));
  }

  Future<List<MessageModel>> _getMessages(String conversationId) async {
    final results = await _dbService.query(
      'messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'created_at ASC',
    );
    return results.map((e) => MessageModel.fromSqlite(e)).toList();
  }

  @override
  Future<List<ConversationModel>> getMyConversations(String userId) async {
    final db = await _dbService.db;
    final List<Map<String, dynamic>> results = await db.rawQuery('''
    SELECT 
      c.*, 
      j.title as job_title 
    FROM conversations c
    JOIN jobs j ON c.job_id = j.id
    WHERE c.seeker_id = ? OR c.recruiter_id = ?
    ORDER BY c.last_message_at DESC
  ''', [userId, userId]);
    return results.map((e) => ConversationModel.fromSqlite(e)).toList();
  }
}

// Provider cho Repository
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final dbService = ref.watch(sqliteServiceProvider);
  return ChatRepositoryImpl(dbService);
});