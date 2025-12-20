class ConversationModel {
  final String id;
  final String jobId;
  final String seekerId;
  final String recruiterId;
  final DateTime createdAt;
  final DateTime? lastMessageAt;
final String? jobTitle;

  ConversationModel({
    required this.id,
    required this.jobId,
    required this.seekerId,
    required this.recruiterId,
    required this.createdAt,
    this.lastMessageAt,
    this.jobTitle,
  });

  // Chuyển từ Map (SQLite) sang Model
  factory ConversationModel.fromSqlite(Map<String, dynamic> map) {
    return ConversationModel(
      id: map['id'],
      jobId: map['job_id'],
      seekerId: map['seeker_id'],
      recruiterId: map['recruiter_id'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      lastMessageAt: map['last_message_at'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['last_message_at'])
          : null,
          jobTitle: map['job_title'],
    );
  }

  // Chuyển từ Model sang Map để lưu vào SQLite
  Map<String, dynamic> toSqlite() {
    return {
      'id': id,
      'job_id': jobId,
      'seeker_id': seekerId,
      'recruiter_id': recruiterId,
      'created_at': createdAt.millisecondsSinceEpoch,
      'last_message_at': lastMessageAt?.millisecondsSinceEpoch,
    };
  }
}