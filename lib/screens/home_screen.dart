import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_routes.dart';
import '../l10n/app_strings.dart';
import '../main.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _photoPath;
  String _currentUser = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user =
        (ModalRoute.of(context)?.settings.arguments as String?)?.trim() ?? '';
    if (_currentUser != user) {
      _currentUser = user;
      _loadPhoto();
    }
  }

  Future<void> _loadPhoto() async {
    if (_currentUser.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final key = 'doctor_photo_path_${_currentUser.toLowerCase()}';

    if (!mounted) return;
    setState(() => _photoPath = prefs.getString(key));
  }

  Future<void> _pickPhoto() async {
    if (_currentUser.isEmpty) return;

    final picker = ImagePicker();
    final img = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (img == null) return;

    final prefs = await SharedPreferences.getInstance();
    final key = 'doctor_photo_path_${_currentUser.toLowerCase()}';
    await prefs.setString(key, img.path);

    if (!mounted) return;
    setState(() => _photoPath = img.path);
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return AppStrings.t(appState, 'greetMorning');
    if (hour >= 12 && hour < 18) {
      return AppStrings.t(appState, 'greetAfternoon');
    }
    return AppStrings.t(appState, 'greetNight');
  }

  String _formatName(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();

    return parts
        .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
        .join(' ');
  }

  Color _statusColor(String filter) {
    switch (filter) {
      case 'liberados':
        return Colors.green;
      case 'analise':
        return Colors.amber;
      case 'cancelados':
        return Colors.grey;
      case 'operados':
        return Colors.black;
      case 'negativos':
        return Colors.red;
      default:
        return const Color(0xFF0F6E7A);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appState,
      builder: (_, __) {
        final String user =
            (ModalRoute.of(context)?.settings.arguments as String?)?.trim() ??
            '';
        final niceName = _formatName(user);
        final greet = _greeting();

        final gradientColors = appState.darkMode
            ? const [Color(0xFF0B2A2F), Color(0xFF0E4B56)]
            : const [Color(0xFF0F6E7A), Color(0xFF1AA6B7)];

        return Scaffold(
          drawer: _buildDrawer(context),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 18,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Builder(
                            builder: (context) => InkWell(
                              onTap: () => Scaffold.of(context).openDrawer(),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.35),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.menu,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: _pickPhoto,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.18),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                              ),
                              child: ClipOval(
                                child:
                                    _photoPath != null &&
                                        File(_photoPath!).existsSync()
                                    ? Image.file(
                                        File(_photoPath!),
                                        fit: BoxFit.cover,
                                      )
                                    : const Icon(
                                        Icons.person,
                                        color: Colors.white,
                                        size: 56,
                                      ),
                              ),
                            ),
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 20,
                                color: Color(0xFF0F6E7A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '$greet, ${appState.treatment} $niceName',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppStrings.t(appState, 'homeSubtitle'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.10),
                              blurRadius: 18,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _ActionTile(
                              title: AppStrings.t(appState, 'allPatients'),
                              subtitle: AppStrings.t(appState, 'subAll'),
                              icon: Icons.list_alt,
                              color: _statusColor('todos'),
                              onTap: () => _go(context, user, 'todos'),
                            ),
                            const SizedBox(height: 12),
                            _ActionTile(
                              title: AppStrings.t(appState, 'liberados'),
                              subtitle: AppStrings.t(appState, 'subLiberados'),
                              icon: Icons.verified,
                              color: _statusColor('liberados'),
                              onTap: () => _go(context, user, 'liberados'),
                            ),
                            const SizedBox(height: 12),
                            _ActionTile(
                              title: AppStrings.t(appState, 'analise'),
                              subtitle: AppStrings.t(appState, 'subAnalise'),
                              icon: Icons.manage_search,
                              color: _statusColor('analise'),
                              onTap: () => _go(context, user, 'analise'),
                            ),
                            const SizedBox(height: 12),
                            _ActionTile(
                              title: AppStrings.t(appState, 'negativos'),
                              subtitle: AppStrings.t(appState, 'subNegativos'),
                              icon: Icons.block,
                              color: _statusColor('negativos'),
                              onTap: () => _go(context, user, 'negativos'),
                            ),
                            const SizedBox(height: 12),
                            _ActionTile(
                              title: AppStrings.t(appState, 'cancelados'),
                              subtitle: AppStrings.t(appState, 'subCancelados'),
                              icon: Icons.cancel,
                              color: _statusColor('cancelados'),
                              onTap: () => _go(context, user, 'cancelados'),
                            ),
                            const SizedBox(height: 12),
                            _ActionTile(
                              title: AppStrings.t(appState, 'operados'),
                              subtitle: AppStrings.t(appState, 'subOperados'),
                              icon: Icons.local_hospital,
                              color: _statusColor('operados'),
                              onTap: () => _go(context, user, 'operados'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        '© Sua Marca',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              AppStrings.t(appState, 'settings'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(AppStrings.t(appState, 'tipPhoto'))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              value: appState.darkMode,
              onChanged: appState.setDarkMode,
              title: Text(AppStrings.t(appState, 'darkMode')),
            ),
            const Divider(),
            ListTile(
              title: Text(AppStrings.t(appState, 'language')),
              subtitle: Text(_languageLabel()),
              trailing: DropdownButton<String>(
                value: _languageValue(),
                items: [
                  DropdownMenuItem(
                    value: 'pt-BR',
                    child: Text(AppStrings.t(appState, 'lang_ptbr')),
                  ),
                  DropdownMenuItem(
                    value: 'en',
                    child: Text(AppStrings.t(appState, 'lang_en')),
                  ),
                  DropdownMenuItem(
                    value: 'es',
                    child: Text(AppStrings.t(appState, 'lang_es')),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    appState.setLanguage(value);
                  }
                },
              ),
            ),
            const Divider(),
            ListTile(
              title: Text(AppStrings.t(appState, 'treatment')),
              subtitle: Text(appState.treatment),
              trailing: DropdownButton<String>(
                value: appState.treatment,
                items: const [
                  DropdownMenuItem(value: 'Dr.', child: Text('Dr.')),
                  DropdownMenuItem(value: 'Dra.', child: Text('Dra.')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    appState.setTreatment(value);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _languageValue() {
    if (appState.locale.languageCode == 'pt') return 'pt-BR';
    return appState.locale.languageCode;
  }

  String _languageLabel() {
    final value = _languageValue();
    if (value == 'en') return AppStrings.t(appState, 'lang_en');
    if (value == 'es') return AppStrings.t(appState, 'lang_es');
    return AppStrings.t(appState, 'lang_ptbr');
  }

  void _go(BuildContext context, String user, String filter) {
    Navigator.pushNamed(
      context,
      AppRoutes.patients,
      arguments: {'user': user, 'filter': filter},
    );
  }
}

class _ActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: textColor.withOpacity(0.65),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: color),
            ],
          ),
        ),
      ),
    );
  }
}
