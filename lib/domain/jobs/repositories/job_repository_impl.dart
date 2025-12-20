import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/database_service.dart';
import '../../../../core/utils/string_utils.dart'; 
import '../models/job_model.dart';
import 'job_repository.dart';
import '../models/job_filter.dart';

class JobRepositoryImpl implements JobRepository {
  final DatabaseService _dbService;
  
  // Tên bảng đồng bộ với SQLiteService đã định nghĩa
  static const String _tableName = 'jobs';

  JobRepositoryImpl(this._dbService);


//delete job
@override
  Future<void> deleteJob(String jobId) async {
    await _dbService.delete(_tableName, jobId);
  }
  // -----------------------------
  // CREATE JOB
  // -----------------------------
  @override
  Future<void> createJob(JobModel job) async {
    // Sử dụng hàm toSqlite() đã viết trong model để chuẩn hóa dữ liệu
    await _dbService.insert(_tableName, job.toSqlite());
  }
//update job
// Trong class JobRepositoryImpl

// Trong JobRepositoryImpl
// Trong file job_repository_impl.dart

@override
Future<void> updateJob(JobModel job) async {
  await _dbService.update(
    _tableName,    // Tham số 1: Tên bảng (String)
    job.id,        // Tham số 2: ID (String) - Truyền ID vào đây theo đúng DatabaseService
    job.toSqlite(),// Tham số 3: Dữ liệu (Map) - Truyền Map vào đây
  );
}
  // -----------------------------
  // GET JOB LIST (FULL + FILTER)
  // -----------------------------
  @override
  Future<List<JobModel>> getJobs({JobFilter? filter}) async {
    // 1️⃣ Lấy toàn bộ dữ liệu từ SQLite (DatabaseService đã lo phần sắp xếp DESC)
    final List<Map<String, dynamic>> rawData = await _dbService.getAll(_tableName);

    // 2️⃣ Map sang danh sách JobModel sử dụng factory fromSqlite
    var jobs = rawData.map((map) => JobModel.fromSqlite(map)).toList();

    // ---------------------------------------------------------
    // 3️⃣ Lọc dữ liệu tại Client (Dart Side)
    // ---------------------------------------------------------
    if (filter != null) {
      // --- Lọc theo thời gian (Posted Date) ---
      if (filter.postedDate != null) {
        final now = DateTime.now();
        jobs = jobs.where((job) {
          if (job.createdAt == null) return true;
          final diff = now.difference(job.createdAt!).inDays;
          
          if (filter.postedDate == "3 ngày qua") return diff <= 3;
          if (filter.postedDate == "7 ngày qua") return diff <= 7;
          if (filter.postedDate == "30 ngày qua") return diff <= 30;
          return true; // "Mới nhất" hoặc mặc định
        }).toList();
      }

      // --- Tìm kiếm theo từ khóa (Fuzzy Search) ---
      if (filter.searchQuery != null && filter.searchQuery!.isNotEmpty) {
        jobs = jobs.where((job) =>
          StringUtils.fuzzyContains(job.title, filter.searchQuery!) ||
          StringUtils.fuzzyContains(job.description, filter.searchQuery!) ||
          StringUtils.fuzzyContains(job.location, filter.searchQuery!)
        ).toList();
      }

      // --- Lọc theo địa điểm ---
      if (filter.location != null && filter.location!.isNotEmpty) {
        jobs = jobs.where((job) =>
          StringUtils.fuzzyContains(job.location, filter.location!)
        ).toList();
      }

      // --- Lọc theo mức lương (Logic tách số từ String) ---
      if (filter.salary != null && filter.salary!.isNotEmpty) {
        jobs = jobs.where((job) => 
          StringUtils.isSalaryMatch(job.salary, filter.salary!)
        ).toList();
      }
        // 1. Lọc theo Ngành nghề (MỚI)
            if (filter.category != null && filter.category!.isNotEmpty) {
              jobs = jobs.where((job) =>
                // Giả sử trong JobModel bạn có trường category hoặc tag
                StringUtils.fuzzyContains(job.description ?? "", filter.category!) ||
                StringUtils.fuzzyContains(job.title, filter.category!)
              ).toList();
            }
      // --- Lọc theo phúc lợi ---
      if (filter.benefit != null && filter.benefit!.isNotEmpty) {
        jobs = jobs.where((job) =>
          StringUtils.fuzzyContains(job.benefits, filter.benefit!)
        ).toList();
      }
    }

    return jobs;
  }

  // -----------------------------
  // GET JOBS BY RECRUITER ID 
  // -----------------------------
  @override
  Future<List<JobModel>> getJobsByRecruiterId(String recruiterId) async {
    // Sử dụng hàm getWhere đã tối ưu trong DatabaseService
    final rawData = await _dbService.getWhere(_tableName, 'recruiter_id', recruiterId);

    return rawData.map((map) => JobModel.fromSqlite(map)).toList();
  }
  
  // -----------------------------
  // GET JOB DETAIL
  // -----------------------------
  @override
  Future<JobModel?> getJobDetail(String id) async {
    final data = await _dbService.getById(_tableName, id);
    if (data == null) return null;
    
    return JobModel.fromSqlite(data);
  }

//lấy dữ liệu từ bảng DonUngTuyen dựa trên job_id
    @override
    Future<List<Map<String, dynamic>>> getApplicationsByJobId(String jobId) async {
      // Bạn có thể tạo model ApplicationModel nếu muốn, 
      // hoặc dùng Map tạm thời để hiển thị
      return await _dbService.getWhere('DonUngTuyen', 'job_id', jobId);
    }


}
// Provider giữ nguyên logic inject
final jobRepositoryProvider = Provider<JobRepository>((ref) {
  final db = ref.watch(databaseServiceProvider);
  return JobRepositoryImpl(db);
});