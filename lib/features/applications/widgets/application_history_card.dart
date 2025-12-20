import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Cần thêm package intl vào pubspec.yaml để format ngày
import '../../../../domain/applications/models/application_model.dart';

class ApplicationHistoryCard extends StatelessWidget {
  final ApplicationModel app;

  const ApplicationHistoryCard({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    // Format ngày nộp
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(app.appliedDate);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dòng 1: Tiêu đề (Tên Job hoặc Tiêu đề hồ sơ)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    app.title, // Lưu ý: Chỗ này nên hiển thị Tên Công Việc
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildStatusBadge(app.status),
              ],
            ),
            const SizedBox(height: 8),
            
            // Dòng 2: Ngày nộp
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  "Ngày nộp: $dateStr",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            
            // Dòng 3 (Optional): Nếu muốn hiển thị tên file CV
            /*
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.attach_file, size: 14, color: Colors.blue),
                const SizedBox(width: 4),
                Text("CV đã nộp", style: TextStyle(fontSize: 12, color: Colors.blue)),
              ],
            ),
            */
          ],
        ),
      ),
    );
  }

  // Widget hiển thị Badge trạng thái màu sắc
  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'Đã duyệt':
        bgColor = Colors.green.shade100;
        textColor = Colors.green.shade800;
        break;
      case 'Từ chối':
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade800;
        break;
      case 'Chờ duyệt':
      default:
        bgColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}