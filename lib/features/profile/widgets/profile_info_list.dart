import 'package:flutter/material.dart';
import '../../../domain/auth/models/user_model.dart';

class ProfileInfoList extends StatelessWidget {
  final UserModel user;
  const ProfileInfoList({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final bool isRecruiter = user.role == UserRole.recruiter;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildInfoTile(Icons.badge, "Họ và tên", user.fullName ?? "N/A"),
          if (isRecruiter) ...[
            _buildInfoTile(Icons.business, "Tên công ty", user.companyName ?? "N/A"),
            _buildInfoTile(Icons.confirmation_number, "Mã số thuế", user.taxCode ?? "N/A"),
          ],
          _buildInfoTile(Icons.email, "Email", user.email),
          _buildInfoTile(Icons.security, "Vai trò", isRecruiter ? "Nhà tuyển dụng" : "Người tìm việc"),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black)),
      shape: Border(
        bottom: BorderSide(color: Colors.grey[200]!, width: 1), 
      ),
    );
  }
}