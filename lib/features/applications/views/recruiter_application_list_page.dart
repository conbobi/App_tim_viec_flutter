import 'package:app_tim_viec_flutter/domain/applications/models/application_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../viewmodels/recruiter_applications_viewmodel.dart';
import 'pdf_viewer_page.dart';

class RecruiterApplicationListPage extends ConsumerWidget {
  const RecruiterApplicationListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicationsState = ref.watch(recruiterApplicationsViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hồ sơ ứng tuyển"),
        centerTitle: true,
      ),
      body: applicationsState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Lỗi: $e")),
        data: (apps) {
          if (apps.isEmpty) {
            return const Center(child: Text("Chưa có hồ sơ nào ứng tuyển."));
          }
          return ListView.builder(
            itemCount: apps.length,
            // ĐÃ SỬA: Thay itemSubString bằng itemBuilder
            itemBuilder: (context, index) {
              final app = apps[index];
              final bool isPending = app.status == 'Chờ duyệt';

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(app.status).withOpacity(0.2),
                    child: Icon(Icons.person_outline, color: _getStatusColor(app.status)),
                  ),
                  title: Text(app.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Trạng thái: ${app.status}"),
                  trailing: isPending 
                    ? ElevatedButton(
                        onPressed: () => _showApproveDialog(context, ref, app),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: const Text("Duyệt", style: TextStyle(color: Colors.white)),
                      )
                    : const Icon(Icons.check_circle, color: Colors.green),
                  onTap: () {
                    // Có thể mở xem file CV tại đây
                    if (app.cvFileId.isNotEmpty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PDFViewerPage(
                            filePath: app.cvFileId, // Đường dẫn file lưu trong máy
                            title: "CV: ${app.title}",
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Hồ sơ này không đính kèm file CV.")),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
  // Hàm hỗ trợ hiển thị màu theo trạng thái
Color _getStatusColor(String status) {
  switch (status) {
    case 'Đã duyệt': return Colors.green;
    case 'Từ chối': return Colors.red;
    default: return Colors.orange;
  }
}

// Hàm hiển thị Dialog xác nhận
void _showApproveDialog(BuildContext context, WidgetRef ref, ApplicationModel app) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Xác nhận"),
      content: Text("Bạn có chắc chắn muốn duyệt hồ sơ '${app.title}'?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Hủy"),
        ),
        ElevatedButton(
          onPressed: () {
            ref.read(recruiterApplicationsViewModelProvider.notifier)
               .updateStatus(app.id!, 'Đã duyệt');
            Navigator.pop(context);
          },
          child: const Text("Đồng ý"),
        ),
      ],
    ),
  );
}
}
