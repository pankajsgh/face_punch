
import 'package:face_punch/ui/main/ui/main_dashboard.dart';
import 'package:face_punch/ui/auth/presentation/pages/login_page.dart';
import 'package:face_punch/ui/auth/presentation/splash/splashPage.dart';
import 'package:face_punch/ui/dashboard/presentaion/dashboard.dart';
import 'package:material_ui/material_ui.dart';

class Routes {
  static const String login = '/login';
  static const String intro = '/';
  static const String dashboard = '/dashboard';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
        );

      case intro:
        return MaterialPageRoute(
          builder: (_) => const SplashPage(),
        );

      case dashboard:
        return MaterialPageRoute(
          builder: (_) => const MainDashboardScreen(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const SplashPage(),
        );
    }
  }
}
