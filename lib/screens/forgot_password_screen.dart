import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_strings.dart';
import '../main.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController controller = TextEditingController();

  static const String supportWhatsapp = '5521998799934';

  Future<void> _openWhatsApp() async {
    final user = controller.text.trim();

    if (user.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(appState, 'fp_fillField'))),
      );
      return;
    }

    final treatment = appState.treatment;
    final message =
        'Olá! Esqueci minha senha no app Sua Marca.\n'
        'Usuário: $user\n'
        'Tratamento: $treatment\n'
        'Por favor, podem me ajudar?';

    final uri = Uri.parse(
      'https://wa.me/$supportWhatsapp?text=${Uri.encodeComponent(message)}',
    );

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(appState, 'cantOpenWhatsapp'))),
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = appState.darkMode
        ? const [Color(0xFF0B2A2F), Color(0xFF0E4B56)]
        : const [Color(0xFF0F6E7A), Color(0xFF1AA6B7)];

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.t(appState, 'fp_title'))),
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
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.support_agent, size: 44),
                    const SizedBox(height: 10),
                    Text(
                      AppStrings.t(appState, 'fp_subtitle_whats'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppStrings.t(appState, 'fp_hint_whats'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.70),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _openWhatsApp(),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person),
                        labelText: AppStrings.t(appState, 'fp_userLabel'),
                        hintText: AppStrings.t(appState, 'fp_userHint'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _openWhatsApp,
                        icon: const Icon(Icons.chat),
                        label: Text(AppStrings.t(appState, 'fp_openWhats')),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(AppStrings.t(appState, 'fp_back')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
