import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../l10n/app_strings.dart';
import '../main.dart';
import '../services/auth_service.dart';
import '../services/biometric_prefs_service.dart';
import '../services/biometric_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController userController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final AuthService authService = AuthService();
  final BiometricService biometricService = BiometricService();
  final BiometricPrefsService biometricPrefs = BiometricPrefsService();

  bool _checkingBiometric = true;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadBiometricState();
  }

  Future<void> _loadBiometricState() async {
    final available = await biometricService.isAvailable();
    final enabled = await biometricPrefs.isEnabled();

    if (!mounted) return;

    setState(() {
      _biometricAvailable = available;
      _biometricEnabled = enabled;
      _checkingBiometric = false;
    });
  }

  Future<void> login() async {
    final user = userController.text.trim();
    final pass = passwordController.text;

    final ok = authService.login(user, pass);

    if (!ok) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(appState, 'invalidLogin'))),
      );
      return;
    }

    final normalizedUser = user.trim().toLowerCase();

    if (_biometricAvailable && !_biometricEnabled) {
      final enable = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(AppStrings.t(appState, 'enableBiometricTitle')),
          content: Text(AppStrings.t(appState, 'enableBiometricMessage')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppStrings.t(appState, 'notNow')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppStrings.t(appState, 'enable')),
            ),
          ],
        ),
      );

      if (enable == true) {
        final authenticated = await biometricService.authenticate(
          AppStrings.t(appState, 'biometricReason'),
        );

        if (authenticated) {
          await biometricPrefs.enableForUser(normalizedUser);

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.t(appState, 'biometricEnabledSuccess')),
            ),
          );

          setState(() {
            _biometricEnabled = true;
          });
        }
      }
    }

    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.home,
      arguments: normalizedUser,
    );
  }

  Future<void> _loginWithBiometric() async {
    final enabled = await biometricPrefs.isEnabled();
    final savedUser = await biometricPrefs.getSavedUser();

    if (!enabled || savedUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(appState, 'biometricNotEnabled'))),
      );
      return;
    }

    final authenticated = await biometricService.authenticate(
      AppStrings.t(appState, 'biometricReason'),
    );

    if (!authenticated) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(appState, 'biometricFailed'))),
      );
      return;
    }

    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.home,
      arguments: savedUser.trim().toLowerCase(),
    );
  }

  @override
  void dispose() {
    userController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = appState.darkMode
        ? const [Color(0xFF0B2A2F), Color(0xFF0E4B56)]
        : const [Color(0xFF0F6E7A), Color(0xFF1AA6B7)];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 24),
                  Image.asset(
                    '',
                    height: 180,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.image, size: 120, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'SUA MARCA',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.t(appState, 'welcomeSub'),
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  const SizedBox(height: 36),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: userController,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.person),
                            hintText: AppStrings.t(appState, 'loginUser'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock),
                            hintText: AppStrings.t(appState, 'loginPass'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.forgotPassword,
                            ),
                            child: Text(AppStrings.t(appState, 'forgotPass')),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0F6E7A),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              AppStrings.t(appState, 'enter'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (!_checkingBiometric &&
                            _biometricAvailable &&
                            _biometricEnabled)
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: _loginWithBiometric,
                              icon: const Icon(Icons.fingerprint),
                              label: Text(
                                AppStrings.t(appState, 'biometricLogin'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '© Sua Marca',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}