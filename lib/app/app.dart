import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_routes.dart';
import '../core/theme/theme.dart';
import 'package:google_fonts/google_fonts.dart'; // Import thư viện này
import 'package:go_router/go_router.dart'; // Nếu bạn dùng GoRouter
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: const Locale('vi'),
    );
  }
}
