import 'package:flutter/material.dart';
import 'package:ridetrack/screens/auth/login_screen.dart';
import 'package:ridetrack/screens/auth/onboarding_screen.dart';
import 'package:ridetrack/screens/auth/signup_screen.dart';
import 'package:ridetrack/screens/auth/splash_screen.dart';
import 'package:ridetrack/screens/admin/admin_dashboard_screen.dart';
import 'package:ridetrack/screens/driver/driver_shell.dart';
import 'package:ridetrack/screens/passenger/passenger_shell.dart';

class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signup = '/signup';
  static const passengerShell = '/passenger';
  static const driverShell = '/driver';
  static const adminDashboard = '/admin';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case onboarding:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());
      case passengerShell:
        return MaterialPageRoute(builder: (_) => const PassengerShell());
      case driverShell:
        return MaterialPageRoute(builder: (_) => const DriverShell());
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());
      case splash:
      default:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
    }
  }
}
