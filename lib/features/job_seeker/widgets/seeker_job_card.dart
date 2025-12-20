import 'package:flutter/material.dart';
import '../../../domain/jobs/models/job_model.dart';
import 'dart:io';
class SeekerJobCard extends StatelessWidget {
  final JobModel job;
  final VoidCallback onTap;

  const SeekerJobCard({super.key, required this.job, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hiển thị ảnh (nếu có)
              if (job.images.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file( // Đổi từ Image.network sang Image.file
                    File(job.images.first), // Chuyển String path thành File object
                    height: 150, 
                    width: double.infinity, 
                    fit: BoxFit.cover,
                    // Thêm xử lý lỗi nếu file bị xóa hoặc không tìm thấy
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 150,
                        color: Colors.grey[300],
                        child: const Icon(Icons.broken_image, size: 50),
                      );
                    },
                  ),
                ),
              const SizedBox(height: 10),
              Text(
                job.title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              Text(
                "Hạn nộp: ${job.deadline.day}/${job.deadline.month}/${job.deadline.year}",
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 5),
              Text(
                job.benefits, // Hoặc tên công ty nếu bạn đã join bảng
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}