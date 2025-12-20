// core/services/sqlite_service.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/widgets.dart'; 
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SQLiteService {
  SQLiteService._(); 
  static final SQLiteService instance = SQLiteService._();
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    await init();
    return _db!;
  }
// THÊM DÒNG NÀY: Một instance getter để các repository gọi được
  Future<Database> get db async => await database;
  static Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized(); 
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'job_app.db');

    _db = await openDatabase(
      path,
      version: 1, // Lưu ý: Nếu đã lỡ cài app, hãy tăng version lên 2 hoặc Gỡ app cài lại
      onCreate: _onCreate,
      onConfigure: _onConfigure,
    );
  }
  
  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  static Future<void> _onCreate(Database db, int version) async {
    // core/services/sqlite_service.dart
  // 1. Tạo bảng users
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        full_name TEXT,
        role TEXT NOT NULL,
        avatar TEXT,
        company_name TEXT,
        tax_code TEXT,
        created_at INTEGER
      )
    ''');
  

    // 2. Tạo bảng jobs ĐẦY ĐỦ CÁC CỘT
    await db.execute('''
      CREATE TABLE jobs (
        id TEXT PRIMARY KEY,
        recruiter_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        requirements TEXT,
        benefits TEXT,
        contact_email TEXT,
        deadline INTEGER,
        images TEXT,       -- Lưu dưới dạng JSON String
        salary TEXT,       -- Để TEXT vì JobModel của bạn dùng String
        location TEXT,
        salary_label TEXT,
        created_at INTEGER,
        updated_at INTEGER,
        FOREIGN KEY (recruiter_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
    
    // tạo bảng cho đơn ứng tuyển 
    // 3. Tạo bảng DonUngTuyen (Đảm bảo tên cột khớp với dữ liệu từ Model)
  await db.execute('''
    CREATE TABLE DonUngTuyen (
      id TEXT PRIMARY KEY,
      seeker_id TEXT NOT NULL,
      job_id TEXT NOT NULL,
      recruiter_id TEXT NOT NULL,
      title TEXT,
      cv_file_id TEXT,
      applied_date INTEGER,
      status TEXT,
      created_at INTEGER,
      FOREIGN KEY (seeker_id) REFERENCES users (id),
      FOREIGN KEY (job_id) REFERENCES jobs (id)
    )
  ''');
    // Trong hàm _onCreate, thêm 2 bảng mới:
    await db.execute('''
      CREATE TABLE conversations (
        id TEXT PRIMARY KEY,
        job_id TEXT NOT NULL,
        seeker_id TEXT NOT NULL,
        recruiter_id TEXT NOT NULL,
        created_at INTEGER,
        last_message_at INTEGER,
        UNIQUE(job_id, seeker_id, recruiter_id),
        FOREIGN KEY (job_id) REFERENCES jobs (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        sender_id TEXT NOT NULL,
        content TEXT NOT NULL,
        message_type TEXT,
        created_at INTEGER,
        FOREIGN KEY (conversation_id) REFERENCES conversations (id) ON DELETE CASCADE
      )
    ''');
  
  
  await db.execute('CREATE INDEX idx_applied_job ON DonUngTuyen (job_id)');
    await db.execute('CREATE INDEX idx_users_email ON users (email)');
    await db.execute('CREATE INDEX idx_jobs_recruiter ON jobs (recruiter_id)');
  }

  // --- Hàm CRUD giữ nguyên ---
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return db.insert(table, data, conflictAlgorithm: ConflictAlgorithm.replace);
  }
  
  Future<int> update(String table, Map<String, dynamic> data, {String? where, List<Object?>? whereArgs}) async {
    final db = await database;
    return db.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(String table, {String? where, List<Object?>? whereArgs}) async {
    final db = await database;
    return db.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<Object?>? whereArgs, String? orderBy}) async {
    final db = await database;
    return db.query(table, where: where, whereArgs: whereArgs, orderBy: orderBy);
  }
}

final sqliteServiceProvider = Provider<SQLiteService>((ref) {
  return SQLiteService.instance;
});