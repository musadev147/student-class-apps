import 'package:get/get.dart';
import '../../presentation/screens/splash_screen.dart';
import '../../presentation/screens/main_navigation_screen.dart';
import '../../presentation/screens/course_details_screen.dart';
import '../../presentation/screens/lesson_player_screen.dart';
import '../../presentation/screens/quiz_screen.dart';
import '../../presentation/screens/admin_login_screen.dart';
import '../../presentation/screens/admin_dashboard_screen.dart';

class Routes {
  static const String splash = '/splash';
  static const String home = '/home'; // Points to MainNavigationScreen (which hosts Dashboard, Courses, Downloads, Profile)
  static const String courseDetails = '/course_details';
  static const String lessonPlayer = '/lesson_player';
  static const String quiz = '/quiz';
  static const String adminLogin = '/admin_login';
  static const String adminDashboard = '/admin_dashboard';
}

class AppPages {
  static const initial = Routes.splash;

  static final routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const MainNavigationScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.courseDetails,
      page: () => const CourseDetailsScreen(),
    ),
    GetPage(
      name: Routes.lessonPlayer,
      page: () => const LessonPlayerScreen(),
    ),
    GetPage(
      name: Routes.quiz,
      page: () => const QuizScreen(),
    ),
    GetPage(
      name: Routes.adminLogin,
      page: () => const AdminLoginScreen(),
    ),
    GetPage(
      name: Routes.adminDashboard,
      page: () => const AdminDashboardScreen(),
    ),
  ];
}
