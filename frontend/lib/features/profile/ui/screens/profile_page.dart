import 'package:flutter/material.dart';
import 'package:glow_skin/features/profile/logic/models/user_profile.dart';
import 'package:glow_skin/features/profile/logic/profile_controller.dart';
import 'package:glow_skin/features/profile/ui/screens/edit_profile_page.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:provider/provider.dart';

/// Figma: "حسابي" — tab الحساب (SD-12)
/// اللوجو والعنوان، كارت المستخدمة، ٣ إحصائيات، Glowy Premium، والقايمة.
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
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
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

  /// لسه مفيش اشتراك في الباك
  void _subscribe() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.tr('premium_soon'))));
  }

  @override
  Widget build(BuildContext context) {
    final a = _account;
    final isAr = context.watch<LocaleProvider>().languageCode == 'ar';

    return Scaffold(
      backgroundColor: AppColors.profileBg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _load,
          color: AppColors.profileAccent,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 120),
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppLogo(fontSize: 24),
              ),
              const SizedBox(height: 10),
              Text(
                context.tr('my_account'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.profileInk,
                ),
              ),
              const SizedBox(height: 10),
              if (_loading && a == null)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.profileAccent,
                    ),
                  ),
                )
              else if (a == null)
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: Center(
                    child: TextButton(
                      onPressed: _load,
                      child: Text(context.tr('try_again')),
                    ),
                  ),
                )
              else ...[
                _UserCard(
                  name: a.profile.name,
                  email: a.profile.email,
                  onEdit: _openEdit,
                ),
                const SizedBox(height: 12),

                // ───── الإحصائيات ─────
                Row(
                  children: [
                    _Stat(
                      gradient: AppColors.tilePurple,
                      icon: Icons.water_drop_outlined,
                      value: a.skinType == null
                          ? '—'
                          : context.tr(
                              'skin_short_${a.skinType!.toLowerCase()}',
                            ),
                      label: context.tr('skin_type_label'),
                    ),
                    const SizedBox(width: 9),
                    _Stat(
                      gradient: AppColors.tilePink,
                      icon: Icons.center_focus_weak_rounded,
                      value: a.concernsCount == null
                          ? '—'
                          : context.digits(a.concernsCount!),
                      label: context.tr('visible_concerns_label'),
                    ),
                    const SizedBox(width: 9),
                    _Stat(
                      gradient: AppColors.tileOrange,
                      icon: Icons.calendar_today_outlined,
                      value: a.lastAnalysisDate == null
                          ? '—'
                          : '${context.digits(a.lastAnalysisDate!.day)} '
                                '${context.tr('month_${a.lastAnalysisDate!.month}')}',
                      label: context.tr('last_analysis_short'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _PremiumCard(onSubscribe: _subscribe),
                const SizedBox(height: 12),

                // ───── القايمة ─────
                Container(
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      _MenuRow(
                        gradient: AppColors.tilePink,
                        icon: Icons.favorite_border_rounded,
                        title: context.tr('favorites'),
                        value: context
                            .tr('n_products')
                            .replaceAll(
                              '{n}',
                              context.digits(a.favoritesCount),
                            ),
                        onTap: () => _openNamed(AppRoutes.favorites),
                      ),
                      const _Line(),
                      _MenuRow(
                        gradient: AppColors.tileOrange,
                        icon: Icons.notifications_none_rounded,
                        title: context.tr('notifications'),
                        trailing: Transform.scale(
                          scale: 0.8,
                          child: Switch(
                            value: _notifications,
                            activeThumbColor: Colors.white,
                            activeTrackColor: AppColors.profileAccent,
                            onChanged: (v) =>
                                setState(() => _notifications = v),
                          ),
                        ),
                      ),
                      const _Line(),
                      _MenuRow(
                        gradient: AppColors.tilePurple,
                        icon: Icons.language_rounded,
                        title: context.tr('language'),
                        value: isAr ? 'العربية' : 'English',
                        onTap: () => _openNamed(AppRoutes.language),
                      ),
                      const _Line(),
                      _MenuRow(
                        gradient: AppColors.tileGreen,
                        icon: Icons.verified_user_outlined,
                        title: context.tr('privacy_terms'),
                        onTap: () => Navigator.pushNamed(
                          context,
                          AppRoutes.privacyPolicy,
                        ),
                      ),
                      const _Line(),
                      _MenuRow(
                        gradient: AppColors.tileRed,
                        icon: Icons.logout_rounded,
                        title: context.tr('logout'),
                        danger: true,
                        onTap: _logout,
                      ),
                    ],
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

/// كارت أبيض بحدود رمادي وظل خفيف (كل كروت الصفحة)
BoxDecoration _cardDecoration({double radius = 22}) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: AppColors.profileCardBorder),
  boxShadow: const [
    BoxShadow(
      color: AppColors.cardShadow,
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ],
);

/// الصورة + الاسم + الإيميل + زرار "تعديل"
class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.name,
    required this.email,
    required this.onEdit,
  });

  final String name;
  final String email;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.profileAvatarBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              size: 30,
              color: AppColors.profileAccent,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.profileInk,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.profileMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.white,
            shape: const StadiumBorder(
              side: BorderSide(color: AppColors.editChipBorder, width: 1.2),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onEdit,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: AppColors.profileAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      context.tr('edit'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.profileAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// مربع أيقونة ملون (الإحصائيات والقايمة)
class _IconTile extends StatelessWidget {
  const _IconTile({required this.gradient, required this.icon, this.size = 36});

  final LinearGradient gradient;
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, size: size * 0.52, color: Colors.white),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.gradient,
    required this.icon,
    required this.value,
    required this.label,
  });

  final LinearGradient gradient;
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(6, 12, 6, 12),
        decoration: _cardDecoration(radius: 20),
        child: Column(
          children: [
            _IconTile(gradient: gradient, icon: icon),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.profileInk,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.profileText,
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// كارت Glowy Premium + زرار "اشترك"
class _PremiumCard extends StatelessWidget {
  const _PremiumCard({required this.onSubscribe});

  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsetsDirectional.only(start: 14, end: 20),
      decoration: BoxDecoration(
        color: AppColors.premiumBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.premiumBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.workspace_premium_outlined,
              size: 19,
              color: AppColors.profileAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('premium_title'),
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.profileInk,
                  ),
                ),
                Text(
                  context.tr('premium_subtitle'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.profileText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          DecoratedBox(
            decoration: const ShapeDecoration(
              gradient: AppColors.subscribeGradient,
              shape: StadiumBorder(),
            ),
            child: Material(
              color: Colors.transparent,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: onSubscribe,
                child: SizedBox(
                  width: 74,
                  height: 32,
                  child: Center(
                    child: Text(
                      context.tr('subscribe'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.gradient,
    required this.icon,
    required this.title,
    this.value,
    this.trailing,
    this.onTap,
    this.danger = false,
  });

  final LinearGradient gradient;
  final IconData icon;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// تسجيل الخروج: النص أحمر ومفيش سهم
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 62,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: [
              _IconTile(gradient: gradient, icon: icon, size: 38),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: danger ? AppColors.logoutText : AppColors.profileInk,
                  ),
                ),
              ),
              if (value != null)
                Text(
                  value!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.profileText,
                  ),
                ),
              if (trailing != null) trailing!,
              if (trailing == null && !danger) ...[
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 13,
                  color: AppColors.profileMuted,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) => const Divider(
    height: 1,
    thickness: 1,
    indent: 66,
    endIndent: 20,
    color: AppColors.menuDivider,
  );
}
