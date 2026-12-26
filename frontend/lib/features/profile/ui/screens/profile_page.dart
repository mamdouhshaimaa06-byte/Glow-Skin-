import 'package:flutter/material.dart';
import 'package:glow_skin/features/profile/logic/models/user_profile.dart';
import 'package:glow_skin/features/profile/logic/profile_controller.dart';
import 'package:glow_skin/features/profile/ui/screens/edit_profile_page.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:provider/provider.dart';

/// Figma: "حسابي" — tab الحساب (SD-12)
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  AccountSummary? _account;
  bool _loading = true;

  /// الإشعارات: بتتعرض بس ومش شغالة (قرار الفريق)
  bool _notifications = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final lang = context.read<LocaleProvider>().languageCode;
    setState(() => _loading = true);
    final a = await ProfileController.loadAccount(lang: lang);
    if (!mounted) return;
    setState(() {
      _account = a;
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await ProfileController.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
  }

  Future<void> _openEdit() async {
    final profile = _account?.profile;
    if (profile == null) return;
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfilePage(profile: profile)),
    );
    if (changed == true) _load();
  }

  /// بنروح بالاسم: Profile ما بيعملش import لصفحات Product و Preferences
  Future<void> _openNamed(String route) async {
    await Navigator.pushNamed(context, route);
    if (mounted) _load(); // عدد المفضلة ممكن يكون اتغير
  }

  @override
  Widget build(BuildContext context) {
    final a = _account;
    final isAr = context.watch<LocaleProvider>().languageCode == 'ar';

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: RefreshIndicator(
          onRefresh: _load,
          color: AppColors.brandPurple,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 110),
            children: [
              _Header(
                name: a?.profile.name ?? '',
                email: a?.profile.email ?? '',
                onEdit: a == null ? null : _openEdit,
              ),
              if (_loading && a == null)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(child: CircularProgressIndicator(color: AppColors.brandPurple)),
                )
              else if (a == null)
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: Center(
                    child: TextButton(onPressed: _load, child: Text(context.tr('try_again'))),
                  ),
                )
              else ...[
                // ───── الإحصائيات ─────
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  child: Row(
                    children: [
                      _Stat(
                        icon: Icons.water_drop_outlined,
                        value: a.skinType == null
                            ? '—'
                            : context.tr('skin_short_${a.skinType!.toLowerCase()}'),
                        label: context.tr('skin_type_label'),
                      ),
                      const SizedBox(width: 10),
                      _Stat(
                        icon: Icons.star_border_rounded,
                        value: a.lastScore == null ? '—' : context.digits(a.lastScore!),
                        label: context.tr('last_score'),
                      ),
                      const SizedBox(width: 10),
                      _Stat(
                        icon: Icons.local_fire_department_outlined,
                        iconColor: const Color(0xFFFF8C00),
                        value: context.digits(a.streak),
                        label: context.tr('streak_days'),
                      ),
                    ],
                  ),
                ),

                // ───── القايمة ─────
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        _MenuRow(
                          icon: Icons.favorite_border_rounded,
                          title: context.tr('favorites'),
                          value: context
                              .tr('n_products')
                              .replaceAll('{n}', context.digits(a.favoritesCount)),
                          onTap: () => _openNamed(AppRoutes.favorites),
                        ),
                        const _Line(),
                        _MenuRow(
                          icon: Icons.notifications_none_rounded,
                          title: context.tr('notifications'),
                          trailing: Switch(
                            value: _notifications,
                            activeThumbColor: Colors.white,
                            activeTrackColor: AppColors.brandPurple,
                            onChanged: (v) => setState(() => _notifications = v),
                          ),
                        ),
                        const _Line(),
                        _MenuRow(
                          icon: Icons.language_rounded,
                          title: context.tr('language'),
                          value: isAr ? 'العربية' : 'English',
                          onTap: () => _openNamed(AppRoutes.language),
                        ),
                        const _Line(),
                        _MenuRow(
                          icon: Icons.verified_user_outlined,
                          title: context.tr('privacy_terms'),
                          onTap: () => Navigator.pushNamed(context, AppRoutes.privacyPolicy),
                        ),
                        const _Line(),
                        _MenuRow(
                          icon: Icons.logout_rounded,
                          title: context.tr('logout'),
                          danger: true,
                          showChevron: false,
                          onTap: _logout,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// الجزء اللي فوق: الخلفية المتدرجة + الصورة + القلم + الاسم
class _Header extends StatelessWidget {
  const _Header({required this.name, required this.email, this.onEdit});

  final String name;
  final String email;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 250,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              ClipPath(
                clipper: _CurveClipper(),
                child: Container(
                  height: 190,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [Color(0xFFED4880), Color(0xFF8B4CEF)],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Text(
                    context.tr('my_account'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 116,
                      height: 116,
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [Color(0xFFED4880), Color(0xFF8B4CEF)]),
                      ),
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.bgSoftPurple,
                          border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 4)),
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          size: 52,
                          color: AppColors.brandPurple,
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      bottom: 4,
                      start: 0,
                      child: Material(
                        color: const Color(0xFFDF4990),
                        shape: const CircleBorder(
                          side: BorderSide(color: Colors.white, width: 3),
                        ),
                        child: IconButton(
                          tooltip: context.tr('edit_profile'),
                          visualDensity: VisualDensity.compact,
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.titleDark,
          ),
        ),
        const SizedBox(height: 2),
        Text(email, style: const TextStyle(color: AppColors.hint, fontSize: 13)),
      ],
    );
  }
}

class _CurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..lineTo(0, s.height - 40)
    ..quadraticBezierTo(s.width / 2, s.height + 30, s.width, s.height - 40)
    ..lineTo(s.width, 0)
    ..close();

  @override
  bool shouldReclip(_CurveClipper old) => false;
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor = const Color(0xFF8B4CEF),
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.titleDark,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: AppColors.hint),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    this.value,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFFDF4990) : AppColors.titleDark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: danger ? AppColors.bgSoftPink : AppColors.bgSoftPurple,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: danger ? const Color(0xFFDF4990) : AppColors.brandPurple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color),
              ),
            ),
            if (value != null)
              Text(value!, style: const TextStyle(color: AppColors.hint, fontSize: 13)),
            if (trailing != null) trailing!,
            if (trailing == null && showChevron) ...[
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded, color: AppColors.hint),
            ],
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 16, endIndent: 16, color: AppColors.dividerSoft);
}
