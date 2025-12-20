class JobFilter {
  final String? location;
  final String? salary;
  // Thêm các trường mới
  final String? category;   // Ngành nghề
  final String? postedDate; // Ngày đăng
  final String? benefit;    // Phúc lợi
final String? searchQuery; // Thêm trường tìm kiếm
  const JobFilter({
    this.location,
    this.salary,
    this.category,
    this.postedDate,
    this.benefit,
    this.searchQuery, //  Thêm vào constructor
  });

  JobFilter copyWith({
    String? location,
    String? salary,
    String? category,
    String? postedDate,
    String? benefit,
    String? searchQuery, //  Thêm vào copyWith
  }) {
    // Logic: Nếu truyền vào null thì giữ nguyên, nếu truyền chuỗi rỗng "" thì xóa filter đó
    return JobFilter(
      location: location ?? this.location,
      salary: salary ?? this.salary,
      category: category ?? this.category,
      postedDate: postedDate ?? this.postedDate,
      benefit: benefit ?? this.benefit,
      searchQuery: searchQuery ?? this.searchQuery, // Cập nhật
    );
  }

  // Hàm này dùng để xóa 1 field cụ thể (set về null)
  JobFilter removeField(String fieldName) {
    switch (fieldName) {
      case 'location': return JobFilter(salary: salary, category: category, postedDate: postedDate, benefit: benefit);
      case 'salary': return JobFilter(location: location, category: category, postedDate: postedDate, benefit: benefit);
      case 'category': return JobFilter(location: location, salary: salary, postedDate: postedDate, benefit: benefit);
      case 'postedDate': return JobFilter(location: location, salary: salary, category: category, benefit: benefit);
      case 'benefit': return JobFilter(location: location, salary: salary, category: category, postedDate: postedDate);
      default: return this;
    }
  }
}