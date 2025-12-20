import 'package:flutter/material.dart';
import '../../../domain/jobs/models/job_model.dart';

class JobDetailContent extends StatelessWidget {
  final JobModel job;

  const JobDetailContent({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Tiêu đề & Lương
          Text(job.title, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(job.description, style: TextStyle(fontSize: 18, color: Colors.grey[700])),
          const Divider(height: 32),

          // Thông tin nhanh
          _infoRow(Icons.monetization_on, "Mức lương:", job.salary),
          _infoRow(Icons.location_on, "Địa điểm:", job.location),
          _infoRow(Icons.work, "Quyền lợi:", job.benefits), // Toàn thời gian/Bán thời gian

          const SizedBox(height: 24),
          Text("Mô tả công việc", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(job.description, style: const TextStyle(fontSize: 16, height: 1.5)),
          
          const SizedBox(height: 24),
          Text("Yêu cầu", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(job.requirements, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.blue),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 4),
          Text(value),
        ],
      ),
    );
  }
}