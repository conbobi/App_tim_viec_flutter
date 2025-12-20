// core/utils/string_utils.dart

class StringUtils {
  // 1. Chuẩn hóa chuỗi: Bỏ dấu, bỏ khoảng trắng, lowercase
  static String normalize(String? str) {
    if (str == null) return "";
    var withDia = 'áàảãạâấầẩẫậăắằẳẵặéèẻẽẹêếềểễệóòỏõọôốồổỗộơớờởỡợúùủũụưứừửữựíìỉĩịýỳỷỹỵđÁÀẢÃẠÂẤẦẨẪẬĂẮẰẲẴẶÉÈẺẼẸÊẾỀỂỄỆÓÒỎÕỌÔỐỒỔỖỘƠỚỜỞỠỢÚÙỦŨỤƯỨỪỬỮỰÍÌỈĨỊÝỲỶỸỴĐ';
    var withoutDia = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeooooooooooooooooouuuuuuuuuuuiiiiiyyyyydAAAAAAAAAAAAAAAAAEEEEEEEEEEEOOOOOOOOOOOOOOOOOUUUUUUUUUUUIIIIIYYYYYD';
    
    for (int i = 0; i < withDia.length; i++) {
      str = str!.replaceAll(withDia[i], withoutDia[i]);
    }
    // Xóa tất cả khoảng trắng và chuyển thường: "Dưới 10 triệu" -> "duoi10trieu"
    return str!.toLowerCase().replaceAll(RegExp(r'\s+'), '');
  }
// Hàm loại bỏ dấu và chuyển về chữ thường
  static String removeDiacritics(String str) {
    var withDiacritics = 'áàảãạăắằẳẵặâấầẩẫậéèẻẽẹêếềểễệíìỉĩịóòỏõọôốồổỗộơớờởỡợúùủũụưứừửữựýỳỷỹỵđÁÀẢÃẠĂẮẰẲẴẶÂẤẦẨẪẬÉÈẺẼẸÊẾỀỂỄỆÍÌỈĨỊÓÒỎÕỌÔỐỒỔỖỘƠỚỜỞỠỢÚÙỦŨỤƯỨỪỬỮỰÝỲỶỸỊĐ';
    var withoutDiacritics = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyydAAAAAAAAAAAAAAAAAEEEEEEEEEEEIIIIIOOOOOOOOOOOOOOOOOUUUUUUUUUUUYYYYYD';
    
    for (int i = 0; i < withDiacritics.length; i++) {
      str = str.replaceAll(withDiacritics[i], withoutDiacritics[i]);
    }
    return str.toLowerCase();
  }
  // 2. Tìm kiếm gần đúng (Fuzzy Search)
  static bool fuzzyContains(String source, String query) {
    if (source == null) return false;
    final normalizedSource = removeDiacritics(source);
    final normalizedQuery = removeDiacritics(query);
    return normalizedSource.contains(normalizedQuery);
  }

  // 3. Tách số từ chuỗi (Logic quan trọng cho Lương)
  static List<double> extractNumbers(String text) {
    // Regex lấy số (bao gồm cả số thập phân như 9.5)
    final RegExp regex = RegExp(r'(\d+[\.,]?\d*)');
    final matches = regex.allMatches(text);
    
    List<double> numbers = [];
    for (final m in matches) {
      String? raw = m.group(0)?.replaceAll(',', '.'); // Đổi phẩy thành chấm
      if (raw != null) {
        numbers.add(double.tryParse(raw) ?? 0);
      }
    }
    return numbers;
  }

  // --- LOGIC MỚI: Tự động gắn nhãn lương ---
  static String determineSalaryLabel(String salaryInput) {
    String cleanInput = normalize(salaryInput);

    // Case 1: Thỏa thuận
    if (cleanInput.contains("thoathuan")) {
      return "Thỏa thuận";
    }

    List<double> range = extractNumbers(salaryInput);
    if (range.isEmpty) return "Thỏa thuận"; // Mặc định nếu không tìm thấy số

    // Lấy giá trị đại diện. 
    // Logic: Nếu là khoảng (10-15) thì dùng trung bình hoặc max.
    // Ở đây dùng MAX để xét phân khúc cao nhất mà job có thể đạt tới (hoặc tùy logic cty bạn)
    // Hoặc dùng logic Min để đảm bảo lương cứng.
    // Dưới đây mình dùng logic: Lấy số đầu tiên tìm thấy (Min) để phân loại an toàn.
    double valueToCheck = range.first; 

    if (valueToCheck < 10) {
      return "Dưới 10 triệu";
    } else if (valueToCheck >= 10 && valueToCheck <= 20) {
      return "10 - 20 triệu";
    } else {
      return "Trên 20 triệu";
    }
  }

  // --- LOGIC MỚI QUAN TRỌNG CHO REPOSITORY ---
  // Hàm này trả lời câu hỏi: Mức lương của Job này có khớp với Filter không?
  static bool isSalaryMatch(String jobSalary, String filterSalary) {
    // A. Chuẩn hóa
    String cleanJob = normalize(jobSalary);
    String cleanFilter = normalize(filterSalary);

    // B. Case Thỏa thuận
    if (cleanFilter.contains("thoathuan")) return cleanJob.contains("thoathuan");
    // Nếu lọc theo số mà job là thỏa thuận -> loại bỏ
    if (cleanJob.contains("thoathuan")) return false; 

    // C. Tách số từ Job
    List<double> jobRange = extractNumbers(jobSalary);
    if (jobRange.isEmpty) return false;

    double jobMin = jobRange.first;
    double jobMax = jobRange.length > 1 ? jobRange.last : jobRange.first;

    // D. So sánh Logic (Dùng các từ khóa của filter để check)
    
    // Filter: "Dưới 10 triệu" -> check keyword "duoi10" (do đã normalize)
    if (cleanFilter.contains("duoi10")) {
      return jobMin < 10;
    }
    
    // Filter: "10 - 20 triệu" -> check giao nhau
    if (cleanFilter.contains("10") && cleanFilter.contains("20")) {
       // Logic giao nhau: Max của job >= 10 VÀ Min của job <= 20
       return jobMax >= 10 && jobMin <= 20;
    }

    // Filter: "Trên 20 triệu" -> check keyword "tren20"
    if (cleanFilter.contains("tren20")) {
      return jobMax > 20;
    }

    // Mặc định trả về true nếu không bắt được case nào (hoặc false tùy logic chặt chẽ của bạn)
    return true; 
  }
  // 🎯 HÀM MỚI: CHUẨN HÓA TÊN FILE CHO STORAGE
  static String toSafeFileName(String rawFileName) {
    // 1. Loại bỏ dấu tiếng Việt (Sử dụng hàm normalize đã có nhưng KHÔNG loại bỏ khoảng trắng)
    String safeName = normalize(rawFileName)
        .replaceAll(RegExp(r'\s+'), ' '); // Khôi phục khoảng trắng sau khi bỏ dấu
    
    // 2. Chuyển sang chữ thường
    safeName = safeName.toLowerCase();

    // 3. Thay thế các ký tự không an toàn (khoảng trắng, dấu chấm, v.v.) bằng dấu gạch dưới
    // Giữ lại: chữ cái (a-z), số (0-9), dấu gạch dưới (_), dấu gạch ngang (-)
    safeName = safeName.replaceAll(RegExp(r'[^a-z0-9\-_]+'), '_');

    // 4. Loại bỏ các dấu gạch dưới thừa ở đầu/cuối và gạch dưới kép
    safeName = safeName.replaceAll(RegExp(r'^_+|_+$'), '');
    safeName = safeName.replaceAll(RegExp(r'_{2,}'), '_');

    // Nếu chuỗi trống sau khi chuẩn hóa (ví dụ: chuỗi chỉ chứa ký tự đặc biệt)
    if (safeName.isEmpty) {
      return 'untitled_file';
    }

    return safeName;
  }
}