import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/routine_detail_screen.dart';
import '../screens/routine_builder_screen.dart';
import '../screens/notifications_screen.dart';
import '../models/routine.dart';

class AppRoutes {
  static const String splash = '/';
  static const String dashboard = '/dashboard';
  static const String routineDetail = '/routine-detail';
  static const String routineBuilder = '/routine-builder';
  static const String notifications = '/notifications';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildPageRoute(const SplashScreen(), settings);
      case dashboard:
        return _buildPageRoute(const DashboardScreen(), settings);
      case routineDetail:
        final routine = settings.arguments as Routine;
        return _buildPageRoute(RoutineDetailScreen(routine: routine), settings);
      case routineBuilder:
        final routine = settings.arguments as Routine?;
        return _buildPageRoute(RoutineBuilderScreen(existingRoutine: routine), settings);
      case notifications:
        return _buildPageRoute(const NotificationsScreen(), settings);
      default:
        return _buildPageRoute(
          Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
          settings,
        );
    }
  }

  static PageRoute _buildPageRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);
        return SlideTransition(position: offsetAnimation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}