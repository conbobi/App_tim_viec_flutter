import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'sqlite_service.dart'; // Import service SQLite

class DatabaseService {
  final SQLiteService _sqliteService;
  final Uuid _uuid = const Uuid();

  DatabaseService(this._sqliteService);

  // ----------------------------------------------------------------
  // Helper: Chuẩn hóa dữ liệu trước khi lưu vào SQLite
  // ----------------------------------------------------------------
  Map<String, dynamic> _prepareDataForInsert(Map<String, dynamic> data) {
    final Map<String, dynamic> prepared = Map.from(data);

    // 1. Xử lý ID: Nếu chưa có 'id', tự tạo UUID
    if (!prepared.containsKey('id')) {
      prepared['id'] = _uuid.v4();
    }

    // 2. Xử lý Timestamp: Thêm 'created_at' dạng miliseconds (INTEGER)
    if (!prepared.containsKey('created_at')) {
      prepared['created_at'] = DateTime.now().millisecondsSinceEpoch;
    }

    return prepared;
  }

  // ----------------------------------------------------------------
  // CÁC HÀM CRUD (Mapping từ logic Firestore sang SQLite)
  // ----------------------------------------------------------------

  // 1. Tạo User Profile
  Future<void> createUserProfile(Map<String, dynamic> userData) async {
    final dataToSave = _prepareDataForInsert(userData);
    await _sqliteService.insert('users', dataToSave);
  }

  // 2. Hàm insert tổng quát
  Future<String> insert(String table, Map<String, dynamic> data) async {
    final dataToSave = _prepareDataForInsert(data);
    await _sqliteService.insert(table, dataToSave);
    return dataToSave['id'] as String;
  }

  // 3. Hàm lấy toàn bộ dữ liệu từ bảng
  Future<List<Map<String, dynamic>>> getAll(String table) async {
    final result = await _sqliteService.query(
      table,
      orderBy: 'created_at DESC',
    );
    return result.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // 4. Lấy 1 document theo ID
  Future<Map<String, dynamic>?> getById(String table, String id) async {
    final results = await _sqliteService.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );

    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }

  // 5. Lấy documents theo điều kiện
  Future<List<Map<String, dynamic>>> getWhere(
    String table,
    String field,
    dynamic value,
  ) async {
    final results = await _sqliteService.query(
      table,
      where: '$field = ?', 
      whereArgs: [value],
      orderBy: 'created_at DESC',
    );

    return results.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  // 6. Update document
  Future<void> update(
    String table,
    String id,
    Map<String, dynamic> data,
  ) async {
    final dataToUpdate = Map<String, dynamic>.from(data);
    
    // Thêm updated_at
    //dataToUpdate['updated_at'] = DateTime.now().millisecondsSinceEpoch;

    // ✅ ĐÃ SỬA: Không gọi _sqliteService.database nữa
    // Gọi trực tiếp hàm update mà bạn đã viết trong SQLiteService
    await _sqliteService.update(
      table,
      dataToUpdate,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 7. Delete document
  Future<void> delete(String table, String id) async {
    // ✅ ĐÃ SỬA: Gọi trực tiếp hàm delete của SQLiteService
    await _sqliteService.delete(
      table,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

// ----------------------------------------------------------------
// PROVIDER
// ----------------------------------------------------------------
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  // Inject SQLiteService vào DatabaseService
  final sqliteService = ref.watch(sqliteServiceProvider);
  return DatabaseService(sqliteService);
});