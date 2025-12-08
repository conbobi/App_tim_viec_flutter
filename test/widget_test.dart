import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Import class App chính của bạn
import 'package:app_tim_viec_flutter/app/app.dart'; 

void main() {
  testWidgets('Kiểm tra màn hình Login hiển thị đúng', (WidgetTester tester) async {
    // 1. Build App
    // QUAN TRỌNG: Vì dùng Riverpod, phải bọc App trong ProviderScope
    // Nếu không có ProviderScope, test sẽ báo lỗi "No ProviderScope found"
    await tester.pumpWidget(
      const ProviderScope(
        child: App(),
      ),
    );

    // 2. Chờ cho các animation/chuyển trang hoàn tất (vì App có Router chuyển hướng)
    await tester.pumpAndSettle();

    // 3. Kiểm tra xem các phần tử của màn hình Login có xuất hiện không
    // (Dựa trên code Login bạn đã viết trước đó)
    
    // Tìm xem có chữ "Login" hoặc "Đăng nhập" nào trên màn hình không
    // Lưu ý: Sửa chuỗi text này khớp với title trong AppBar hoặc Button của bạn
    expect(find.text('Đăng nhập'), findsOneWidget); 
    
    // Tìm xem có ô nhập liệu (TextField) nào không (thường là Email và Pass)
    expect(find.byType(TextField), findsAtLeastNWidgets(1));

    // 4. Kiểm tra chắc chắn là KHÔNG CÓ số 0 (của app mặc định cũ)
    expect(find.text('0'), findsNothing);
  });
}