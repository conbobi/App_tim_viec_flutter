// features/jobs/widgets/job_card_item.dart

import 'package:flutter/material.dart';
import '../../../domain/jobs/models/job_model.dart';
import 'package:go_router/go_router.dart';
class JobCardItem extends StatelessWidget {
  final JobModel job;
  const JobCardItem({super.key, required this.job});

@override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell( // Thêm InkWell để bắt sự kiện click
        onTap: () => context.push('/recruiter/jobs/${job.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(job.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text(job.description),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(job.salary, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}