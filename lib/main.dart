import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/vehicle_provider.dart';
import 'providers/parking_log_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/student_provider.dart';
import 'providers/employee_provider.dart';
import 'screens/splash/splash_screen.dart';

import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const SmartGateApp());
}

class SmartGateApp extends StatelessWidget {
  const SmartGateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => StudentProvider()..loadStudents()),
        ChangeNotifierProvider(
            create: (_) => EmployeeProvider()..loadEmployees()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
            create: (_) => VehicleProvider()..loadVehicles()),

        // 🔑 PARKING LOG TANPA AUTO LOAD
        ChangeNotifierProvider(
          create: (_) => ParkingLogProvider(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SmartGate Parkir',
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
