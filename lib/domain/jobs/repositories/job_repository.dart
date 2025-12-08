import '../models/job_model.dart';

abstract class JobRepository {
  Future<void> createJob(JobModel job);
  // Các hàm khác: getJobs, updateJob, deleteJob...
}