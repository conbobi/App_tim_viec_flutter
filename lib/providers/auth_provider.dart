import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? currentUser;
  bool isLoading = false;
  String? error;

  Future<void> login(String email, String password) async {
    isLoading = true;
    notifyListeners();

    final user = await _authService.signIn(email, password);

    if (user == null) {
      error = "Sai email hoặc mật khẩu";
    } else {
      currentUser = user;
      error = null;
    }

    isLoading = false;
    notifyListeners();
  }

  Future<String?> register(String email, String password, String role) async {
    isLoading = true;
    notifyListeners();

    final err = await _authService.signUp(email, password, role);

    isLoading = false;
    notifyListeners();

    return err;
  }

  void logout() {
    _authService.signOut();
    currentUser = null;
    notifyListeners();
  }
}
