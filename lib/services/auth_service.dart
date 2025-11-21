import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../core/session_manager.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class AuthService {
  final supabase = Supabase.instance.client;

  Future<String?> signUp(String email, String password, String role) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
    );

    if (response.user == null) return "Đăng ký thất bại";

    // Lưu thông tin user vào bảng users
    await supabase.from("users").insert({
      "id": response.user!.id,
      "email": email,
      "role": role,
    });

    await FirebaseAnalytics.instance.logEvent(name: "user_registered");

    return null;
  }

  Future<UserModel?> signIn(String email, String password) async {
    final res = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (res.user == null) return null;

    final data = await supabase
        .from("users")
        .select()
        .eq("id", res.user!.id)
        .single();

    await SessionManager.saveUserId(res.user!.id);
    await FirebaseAnalytics.instance.logEvent(name: "user_login");

    return UserModel.fromMap(data);
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
    await SessionManager.clear();
  }
}
