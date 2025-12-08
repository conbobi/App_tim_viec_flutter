import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/auth/models/user_model.dart'; // Nhớ import UserModel

// 1. STATE: Lưu trữ User Object thay vì bool
class AuthState {
  final UserModel? user;
  final bool loading;

  AuthState({this.user, this.loading = false});

  // Helper: Tự động suy ra isLoggedIn từ biến user
  bool get isLoggedIn => user != null;

  AuthState copyWith({UserModel? user, bool? loading}) {
    return AuthState(
      user: user ?? this.user,
      loading: loading ?? this.loading,
    );
  }
}

// 2. NOTIFIER
class AuthStateNotifier extends StateNotifier<AuthState> {
  final Ref ref;

  AuthStateNotifier(this.ref) : super(AuthState(user: null));

  // Hàm này được gọi từ ViewModel sau khi Login/Register thành công
  void setUser(UserModel user) {
    state = AuthState(user: user);
  }

  // Hàm đăng xuất
  void logout() {
    state = AuthState(user: null);
  }
}

// 3. PROVIDER
final authStateProvider = StateNotifierProvider<AuthStateNotifier, AuthState>((ref) {
  return AuthStateNotifier(ref);
});