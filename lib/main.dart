import 'package:flutter/material.dart';

import 'app_state.dart';
import 'core/app_routes.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/patient_detail_screen.dart';
import 'screens/patients_screen.dart';

final AppState appState = AppState();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await appState.load();
  runApp(const SuaMarcaApp());
}

class SuaMarcaApp extends StatelessWidget {
  const SuaMarcaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (_, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Sua Marca',
          locale: appState.locale,
          themeMode: appState.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(useMaterial3: true, brightness: Brightness.light),
          darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
          initialRoute: AppRoutes.login,
          routes: {
            AppRoutes.login: (_) => const LoginScreen(),
            AppRoutes.home: (_) => const HomeScreen(),
            AppRoutes.patients: (_) => const PatientsScreen(),
            AppRoutes.patientDetail: (_) => const PatientDetailScreen(),
            AppRoutes.forgotPassword: (_) => const ForgotPasswordScreen(),
          },
        );
      },
    );
  }
}
