import 'package:flutter/material.dart';

// Models
import '../models/user_role.dart';

// Core Screens
import '../screens/splash_screen.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';

// Group Management
import '../screens/create_group_screen.dart';
import '../screens/join_group_screen.dart';

// Task Management
import '../screens/add_task_screen.dart';
import '../screens/task_details_screen.dart';

// Dashboards
import '../screens/mother_dashboard_screen.dart';
import '../screens/mother_main_screen.dart';
import '../screens/admin_dashboard_screen.dart';
import '../screens/family_member_dashboard_screen.dart';

// NEW: Main Admin Navigation (with bottom navbar)
import '../screens/admin_main_screen.dart';

class AppRoutes {
  // -------------------------
  // ROUTE NAMES
  // -------------------------
  static const String splash = '/';
  static const String login = '/login';

  // Signup Flow
  static const String signup = '/signup';
  static const String createGroup = '/create_group';
  static const String joinGroup = '/join_group';

  // Task Management
  static const String addTask = '/add_task';
  static const String taskDetails = '/task_details';

  // Dashboards
  static const String motherDashboard = '/mother_dashboard';
  static const String adminDashboard = '/admin_dashboard';
  static const String familyMemberDashboard = '/family_member_dashboard';

  // -------------------------
  // ROUTE GENERATOR
  // -------------------------
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {

    // =====================
    // Core Screens
    // =====================
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case signup:
        return MaterialPageRoute(builder: (_) => const SignupScreen());

    // =====================
    // Group Management
    // =====================
      case createGroup:
        return MaterialPageRoute(builder: (_) => CreateGroupScreen());

      case joinGroup:
        return MaterialPageRoute(builder: (_) => JoinGroupScreen());

    // =====================
    // Task Management
    // =====================
      case addTask:
        return MaterialPageRoute(builder: (_) => AddTaskScreen());

      case taskDetails:
        final args = settings.arguments as Map<String, dynamic>?;
        final userRole =
            args?['userRole'] as UserRole? ?? UserRole.familyMember;

        return MaterialPageRoute(
          builder: (_) => TaskDetailsScreen(userRole: userRole),
        );

    // =====================
    // Dashboards
    // =====================

    /// ✔ ADMIN NAVIGATION (with bottom navbar)
      case adminDashboard:
        return MaterialPageRoute(
          builder: (_) => const AdminMainScreen(),
        );

      /// Mother
      case motherDashboard:
        return MaterialPageRoute(
          builder: (_) => const MotherMainScreen(),
        );

    /// Family Member
      case familyMemberDashboard:
        return MaterialPageRoute(
          builder: (_) => FamilyMemberDashboardScreen(),
        );

    // =====================
    // Unknown Route
    // =====================
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text(
                'Error: Unknown route: ${settings.name}',
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        );
    }
  }
}
