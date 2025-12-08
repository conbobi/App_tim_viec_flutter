import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';

class CloudinaryService {
  // Hàm upload ảnh lên Cloudinary
  // Input: File ảnh từ máy điện thoại
  // Output: Đường link ảnh (String) để lưu vào Supabase
  Future<String?> uploadImage(File imageFile) async {
    // 1. Tạo URL API
    final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/${AppConstants.cloudinaryCloudName}/image/upload');

    // 2. Tạo Request Multipart (Gửi file)
    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = AppConstants.cloudinaryUploadPreset // Cái chìa khóa Unsigned
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    try {
      // 3. Gửi Request
      final response = await request.send();

      // 4. Xử lý phản hồi
      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonMap = jsonDecode(responseString);
        
        // Trả về đường dẫn ảnh an toàn (https)
        return jsonMap['secure_url'] as String;
      } else {
        throw Exception('Upload thất bại: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Lỗi kết nối Cloudinary: $e');
    }
  }
  
  // Có thể thêm hàm upload nhiều ảnh: uploadMultipleImages(List<File> files)
  // --- HÀM MỚI: Upload nhiều ảnh cùng lúc ---
  Future<List<String>> uploadMultipleImages(List<File> files) async {
    List<String> imageUrls = [];
    
    // Dùng Future.wait để upload song song cho nhanh (hoặc dùng vòng lặp for)
    // Ở đây dùng vòng lặp cho an toàn và dễ debug
    for (var file in files) {
      try {
        final url = await uploadImage(file);
        if (url != null) {
          imageUrls.add(url);
        }
      } catch (e) {
        print("Lỗi upload 1 ảnh: $e");
        // Tùy chọn: Có thể throw lỗi hoặc bỏ qua ảnh lỗi
      }
    }
    return imageUrls;
  }
}

// Tạo Provider để các nơi khác dùng được
final cloudinaryServiceProvider = Provider<CloudinaryService>((ref) {
  return CloudinaryService();
});