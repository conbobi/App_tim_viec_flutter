import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/auth/repositories/auth_repository.dart';
import '../../../app/session/auth_state_provider.dart';
import '../../../domain/auth/repositories/auth_repository_impl.dart';
import '../../../domain/auth/models/user_model.dart';

class LoginState {
  final bool isLoading;
  final String? error;
  LoginState({this.isLoading = false, this.error});
  LoginState copyWith({bool? isLoading, String? error}) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthViewModel extends StateNotifier<LoginState> {
  final Ref ref;
  final AuthRepository authRepo;

  AuthViewModel({required this.ref, required this.authRepo}) : super(LoginState());

  // --- HÀM LOGIN ---
  Future<bool> login(String email, String pass) async {
    // ... (Code login của bạn giữ nguyên) ...
    if (email.isEmpty || pass.length < 6) {
      state = state.copyWith(error: "Email hoặc mật khẩu không hợp lệ");
      return false;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final user = await authRepo.login(email, pass);
      state = state.copyWith(isLoading: false);
      ref.read(authStateProvider.notifier).setUser(user);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  // --- HÀM REGISTER (Phải nằm TRONG class AuthViewModel) ---
  // Bạn đã copy đoạn này nhưng để nó nằm ngoài class
  Future<bool> register({
    required String email,
    required String pass,
    required String fullName,
    required UserRole role,
    String? companyName,
    String? taxCode,
  }) async {
    // 1. Validate dữ liệu
    if (email.isEmpty || pass.length < 6 || fullName.isEmpty) {
      state = state.copyWith(error: "Vui lòng nhập đầy đủ thông tin");
      return false;
    }

    // Nếu là Nhà tuyển dụng thì bắt buộc phải có tên công ty
    if (role == UserRole.recruiter && (companyName == null || companyName.isEmpty)) {
      state = state.copyWith(error: "Nhà tuyển dụng cần nhập tên công ty");
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      // 2. Gọi Repository
      final user = await authRepo.register(
        email: email,
        password: pass,
        role: role,
        fullName: fullName,
        companyName: companyName,
        taxCode: taxCode,
      );

      state = state.copyWith(isLoading: false);

      // 3. Update Session
      ref.read(authStateProvider.notifier).setUser(user);

      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  } // <--- DẤU ĐÓNG NGOẶC CỦA CLASS PHẢI NẰM Ở ĐÂY

} 

// --- Provider nằm ngoài class ---
final authViewModelProvider = StateNotifierProvider.autoDispose<AuthViewModel, LoginState>((ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return AuthViewModel(ref: ref, authRepo: authRepo);
});