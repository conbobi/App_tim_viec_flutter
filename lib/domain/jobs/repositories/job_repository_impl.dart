import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/database_service.dart'; // Giả sử bạn đã có service này
import '../models/job_model.dart';
import 'job_repository.dart';

class JobRepositoryImpl implements JobRepository {
  final DatabaseService _dbService;
  JobRepositoryImpl(this._dbService);

  @override
  Future<void> createJob(JobModel job) async {
    // Gọi hàm insert của DatabaseService
    // Lưu ý: Tên bảng trên Supabase bạn đặt là gì? Ví dụ: 'jobs' hoặc 'BaiDangCV'
    await _dbService.insert('BaiDangCV', job.toJson());
  }
}

final jobRepositoryProvider = Provider<JobRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return JobRepositoryImpl(dbService);
});