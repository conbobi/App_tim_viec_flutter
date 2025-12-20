import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class StorageService {
  // Hàm upload lẻ (theo cấu trúc cũ của bạn)
  Future<String> uploadFile({
    required String bucketName,
    required String filePath,
    required String fileExtension,
    required String fileName,
  });

  // ✅ THÊM: Để xử lý nhanh danh sách File từ Picker
  Future<List<String>> saveMultipleFiles(List<File> files, {String bucketName = 'images'});
}

class LocalStorageServiceImpl implements StorageService {
  // Trong LocalStorageServiceImpl của bạn
@override
Future<String> uploadFile({
  required String bucketName,
  required String filePath,
  required String fileExtension,
  required String fileName,
}) async {
  final appDir = await getApplicationDocumentsDirectory();
  
  // 1. Phải tạo Directory object
  final savedDir = Directory('${appDir.path}/$bucketName');

  // 2. PHẢI DÙNG recursive: true để tạo toàn bộ cây thư mục nếu chưa có
  if (!await savedDir.exists()) {
    await savedDir.create(recursive: true);
  }

  final finalFileName = '${fileName}_${DateTime.now().millisecondsSinceEpoch}.$fileExtension';
  final String savedPath = '${savedDir.path}/$finalFileName';

  final File sourceFile = File(filePath);
  
  // 3. Kiểm tra file nguồn có tồn tại không trước khi copy
  if (await sourceFile.exists()) {
    await sourceFile.copy(savedPath);
    return savedPath;
  } else {
    throw Exception("File nguồn không tồn tại: $filePath");
  }
}

  @override
  Future<List<String>> saveMultipleFiles(List<File> files, {String bucketName = 'images'}) async {
    List<String> paths = [];
    for (var file in files) {
      // Tận dụng hàm uploadFile đã viết ở trên
      final path = await uploadFile(
        bucketName: bucketName,
        filePath: file.path,
        fileExtension: extension(file.path).replaceAll('.', ''),
        fileName: basenameWithoutExtension(file.path),
      );
      paths.add(path);
    }
    return paths;
  }
}

final storageServiceProvider = Provider<StorageService>((ref) {
  return LocalStorageServiceImpl();
});