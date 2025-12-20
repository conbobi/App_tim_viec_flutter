import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/session/auth_state_provider.dart';
import '../../../domain/auth/models/user_model.dart';
import '../../../domain/auth/repositories/auth_repository_impl.dart';
import '../../../core/services/storage_service.dart';

final profileViewModelProvider = StateNotifierProvider<ProfileViewModel, AsyncValue<UserModel?>>((ref) {
  return ProfileViewModel(ref);
});

class ProfileViewModel extends StateNotifier<AsyncValue<UserModel?>> {
  final Ref _ref;

Future<void> logout() async {
    try {
      // 1. Gọi Repo để xóa dữ liệu lưu trữ (Token, DB, SharedPreferences)
      await _ref.read(authRepositoryProvider).logout();

      // 2. Cập nhật trạng thái AuthState về null
      // Khi dòng này chạy, GoRouter sẽ tự động Redirect
      _ref.read(authStateProvider.notifier).clearSession();
      
    } catch (e) {
      // Xử lý lỗi nếu cần
    }
  }
  ProfileViewModel(this._ref) : super(const AsyncValue.loading()) {
    _loadProfile();
  }

  void _loadProfile() {
    // Lắng nghe sự thay đổi từ authStateProvider (Session)
    final user = _ref.watch(authStateProvider).user;
    state = AsyncValue.data(user);
  }

  // --- HÀM CẬP NHẬT ẢNH ĐẠI DIỆN ---
  Future<void> updateAvatar(String filePath) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    state = const AsyncValue.loading();
    try {
      // 1. Lưu ảnh vào bộ nhớ máy thông qua StorageService
      final savedPath = await _ref.read(storageServiceProvider).uploadFile(
        bucketName: 'avatars',
        filePath: filePath,
        fileExtension: 'jpg',
        fileName: 'avatar_${currentUser.id}',
      );

      // 2. Tạo đối tượng User mới với đường dẫn ảnh đã lưu
      final updatedUser = currentUser.copyWith(avatar: savedPath);

      // 3. Cập nhật vào Database (SQLite)
      await _ref.read(authRepositoryProvider).updateProfile(updatedUser);

      // 4. Cập nhật lại Session toàn cục để các màn hình khác đều thay đổi
      _ref.read(authStateProvider.notifier).updateUser(updatedUser);
      
      state = AsyncValue.data(updatedUser);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  // --- HÀM CẬP NHẬT THÔNG TIN CHỮ ---
  Future<void> updateInfo({String? name, String? company, String? tax}) async {
    final currentUser = state.value;
    if (currentUser == null) return;

    state = const AsyncValue.loading();
    try {
      // Tạo bản sao user với thông tin mới
      final updatedUser = currentUser.copyWith(
        fullName: name ?? currentUser.fullName,
        companyName: company ?? currentUser.companyName,
        taxCode: tax ?? currentUser.taxCode,
      );

      // Cập nhật DB
      await _ref.read(authRepositoryProvider).updateProfile(updatedUser);

      // Cập nhật Session
      _ref.read(authStateProvider.notifier).updateUser(updatedUser);

      state = AsyncValue.data(updatedUser);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

 
}