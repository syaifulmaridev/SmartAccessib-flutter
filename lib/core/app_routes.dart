import 'package:flutter/material.dart';

import '../screens/auth/login_screen.dart';
import '../screens/home/admin_home_screen.dart';
import '../screens/home/user_home_screen.dart';

class AppRoutes {
  static const login = '/login';
  static const adminHome = '/admin-home';
  static const userHome = '/user-home';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case adminHome:
        return MaterialPageRoute(builder: (_) => const AdminHomeScreen());
      case userHome:
        return MaterialPageRoute(builder: (_) => const UserHomeScreen());
    }
    return null;
  }
}
