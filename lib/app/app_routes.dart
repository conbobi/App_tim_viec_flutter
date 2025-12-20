import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// AUTH
import '../features/auth/views/login_page.dart';
import '../features/auth/views/register_page.dart';
import '../domain/auth/models/user_model.dart';
// DASHBOARD
import '../features/dashboard/main_page.dart';
import '../features/dashboard/recruiter_dashboard_page.dart';
// JOBS
import '../core/utils/router_utils.dart';
import 'session/auth_state_provider.dart';
import '../features/jobs/views/job_post_page.dart';
//job_seeker
import '../features/job_seeker/views/seeker_job_detail_page.dart'; // Import trang chi tiết
//recuter
import '../features/jobs/views/job_detail_page.dart';
import '../features/chat/views/chat_detail_page.dart';
final appRouterProvider = Provider<GoRouter>((ref) {
  // LƯU Ý: Phải watch notifier để Router biết khi nào State thay đổi
final authNotifier = ref.watch(authStateProvider.notifier);
  final authState = ref.watch(authStateProvider); // Theo dõi state để dùng trong redirect
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(
      ref.watch(authStateProvider.notifier).stream,
    ),
    redirect: (context, state) {
  final loggedIn = authState.user != null;
  final path = state.uri.toString();

  final isLoggingIn = path == '/login';
  final isRegistering = path == '/register';
  
  // Danh sách các trang mà người đã đăng nhập KHÔNG ĐƯỢC VÀO
  final isAuthPage = isLoggingIn || isRegistering;

  // 1. CHƯA ĐĂNG NHẬP
  if (!loggedIn) {
    // Nếu không phải trang Auth thì đá về Login
    if (!isAuthPage) return '/login';
    return null; // Cho phép ở lại Login/Register
  }

  // 2. ĐÃ ĐĂNG NHẬP
  if (loggedIn) {
    // Nếu đang cố vào trang Auth (Login/Register) -> Phải đá về Dashboard
    if (isAuthPage) {
       final user = authState.user;
       if (user?.role == UserRole.recruiter) {
         return '/dashboard-recruiter';
       } else {
         return '/dashboard-candidate';
       }
    }
    
    // QUAN TRỌNG: Nếu đã ở dashboard rồi thì KHÔNG redirect nữa (Tránh Loop)
    // Nếu path bắt đầu bằng /dashboard -> return null
    if (path.startsWith('/dashboard')) {
       return null;
    }
  }

  return null;
},
    routes: [
      /// AUTH
      GoRoute(path: '/login', builder: (_, __) =>  LoginPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),

      /// DASHBOARD
      GoRoute(path: '/dashboard', builder: (_, __) => const MainPage()),
// 1. Đường cho Ứng viên (Dùng MainPage cũ của bạn)
      GoRoute(
        path: '/dashboard-candidate', 
        builder: (_, __) => const MainPage(),
      ),

  // 2. Đường cho Nhà tuyển dụng
      GoRoute(
        path: '/dashboard-recruiter',
        builder: (_, __) => const RecruiterDashboardPage(),
      ),
  // 3. Route cho trang Đăng Tin (Thêm đoạn này vào)
      GoRoute(
        path: '/jobs/post',
        builder: (_, __) => const JobPostPage(),
      ),
  // 4. Route chi tiết công việc (Nhận id)
    GoRoute(
      path: '/jobs/detail/:id',
      builder: (context, state) {
        // Lấy id từ đường dẫn
        final id = state.pathParameters['id']!;
        return SeekerJobDetailPage(jobId: id);
      },
    ),
    // 5. Route chi tiết dành cho NHÀ TUYỂN DỤNG (Recruiter)
    // Đường dẫn này sẽ khớp với yêu cầu /recruiter/jobs/:id
    GoRoute(
      path: '/recruiter/jobs/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return JobDetailPage(jobId: id); // Trang chứa JobDetailContent
      },
    ),
// Trong app_routes.dart, thêm vào danh sách routes:
      // 6. đến trang chat
      GoRoute(
        path: '/chat/:conversationId', // Tham số động :conversationId
        builder: (context, state) {
          final conversationId = state.pathParameters['conversationId']!;
          return ChatDetailPage(conversationId: conversationId);
        },
      ),
GoRoute(
  path: '/jobs/edit/:id',
  builder: (context, state) {
    final id = state.pathParameters['id']!;
    // Chúng ta sẽ truyền tham số isEditing = true vào JobPostPage để tái sử dụng
    return JobPostPage(jobId: id, isEditing: true);
  },
),
    ],
  );
});
