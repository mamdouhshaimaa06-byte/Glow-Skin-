import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/services/api_service.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/localization/locale_provider.dart';
import 'package:glow_skin/core/widgets/app_background.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/user_profile.dart';
import 'package:glow_skin/features/home/presentation/widgets/home_nav_bar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfile _user = const UserProfile(name: '', email: '');
  bool _loading = true;
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final result = await ApiService.getProfile();

    if (!mounted) return;

    setState(() {
      _loading = false;
      if (result['success']) {
        final user = result['data']; // 👈 data = user object
        _user = UserProfile(
          name: user['name'] ?? '', // 👈 name مش username
          email: user['email'] ?? '',
        );
      }
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
    });
  }

  Future<void> _toggleDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    setState(() => _isDarkMode = value);
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    final lang = localeProvider.languageCode;

    final displayName = _user.name.isNotEmpty
        ? _user.name
        : AppStrings.get('user', lang);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
            child: HomeNavBar(
              currentIndex: 3,
              onTap: (i) {
                if (i == 0) Navigator.pushReplacementNamed(context, '/home');
                if (i == 1) Navigator.pushNamed(context, '/routine');
              },
            ),
          ),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.brandPurple),
              )
            : SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Text(
                        AppStrings.get('profile', lang),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.homeInk,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // User Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.brandPurple.withValues(
                                alpha: 0.1,
                              ),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 35,
                              backgroundColor: AppColors.brandPurple.withValues(
                                alpha: 0.1,
                              ),
                              child: Text(
                                displayName.characters.first.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.brandPurple,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.homeInk,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _user.email,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.homeSlate,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Settings
                      Text(
                        AppStrings.get('settings', lang),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.homeInk,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Dark Mode
                      _buildSettingTile(
                        icon: Icons.dark_mode_outlined,
                        title: AppStrings.get('dark_mode', lang),
                        trailing: Switch(
                          value: _isDarkMode,
                          onChanged: _toggleDarkMode,
                          activeColor: AppColors.brandPurple,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Language
                      _buildSettingTile(
                        icon: Icons.language,
                        title: AppStrings.get('language', lang),
                        trailing: DropdownButton<String>(
                          value: lang,
                          underline: const SizedBox(),
                          items: const [
                            DropdownMenuItem(
                              value: 'ar',
                              child: Text('العربية'),
                            ),
                            DropdownMenuItem(
                              value: 'en',
                              child: Text('English'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              context.read<LocaleProvider>().changeLocale(
                                value,
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Notifications
                      _buildSettingTile(
                        icon: Icons.notifications_none,
                        title: AppStrings.get('notifications', lang),
                        trailing: Switch(
                          value: true,
                          onChanged: (v) {},
                          activeColor: AppColors.brandPurple,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Logout
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _logout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.error.withValues(
                              alpha: 0.1,
                            ),
                            foregroundColor: AppColors.error,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            AppStrings.get('logout', lang),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required Widget trailing,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.brandPurple, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.homeInk,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
