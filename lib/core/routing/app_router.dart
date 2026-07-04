import 'package:flutter/material.dart';

import '../../features/auth/screens/login_screen.dart';
import '../../features/setup/screens/setup_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/customers/screens/customers_screen.dart';
import '../../features/splash/splash_screen.dart';

import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );

      case AppRoutes.setup:
        return MaterialPageRoute(
          builder: (_) => const SetupScreen(),
        );

      case AppRoutes.dashboard:
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
        );

      case AppRoutes.customers:
        return MaterialPageRoute(
          builder: (_) => const CustomersScreen(),
        );

      case AppRoutes.splash:
      default:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        );
    }
  }
}