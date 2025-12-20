import '../models/job_model.dart';
import '../models/job_filter.dart';
abstract class JobRepository {
  Future<void> createJob(JobModel job);
  Future<List<JobModel>> getJobs({JobFilter? filter});
  Future<JobModel?> getJobDetail(String id);
  Future<List<JobModel>> getJobsByRecruiterId(String recruiterId);
  Future<void> deleteJob(String jobId);
  Future<void> updateJob(JobModel job);
  // Các hàm khác: getJobs, updateJob, deleteJob...
}