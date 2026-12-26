import 'package:flutter/material.dart';
import 'package:glow_skin/features/profile/logic/models/user_profile.dart';
import 'package:glow_skin/features/profile/logic/profile_controller.dart';
import 'package:glow_skin/features/profile/ui/widgets/account_dialogs.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';

/// EditProfileForm: الاسم + أهداف البشرة + المنتجات (Quick Questions) — SD-12
/// + تغيير الباسورد (SD-13) + حذف الحساب (SD-14)
/// بترجّع true لو اتحفظ حاجة
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  static const _goals = ['acne', 'blackheads', 'dark_spots', 'wrinkles', 'pores', 'goal_hydration'];

  late final _name = TextEditingController(text: widget.profile.name);
  late final _products = TextEditingController(text: widget.profile.currentProducts.join('، '));
  late final Set<String> _selected = {...widget.profile.skinGoals};
  bool _saving = false;
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    _products.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _nameError = context.trRead('name_required'));
      return;
    }
    setState(() {
      _saving = true;
      _nameError = null;
    });
    final r = await ProfileController.updateProfile(
      name: _name.text,
      skinGoals: _selected.toList(),
      currentProducts: _products.text.split(RegExp(r'[,،]')),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (r['success'] == true) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text((r['error'] ?? context.trRead('something_wrong')).toString())),
      );
    }
  }

  Future<void> _delete() async {
    final deleted = await showDeleteAccountDialog(
      context,
      hasPassword: widget.profile.hasPassword,
    );
    if (!deleted || !mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.trRead('account_deleted'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration box(String label, {String? hint, String? error}) => InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: error,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: AppColors.titleDark,
          title: Text(context.tr('edit_profile')),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            TextField(controller: _name, decoration: box(context.tr('name_label'), error: _nameError)),
            const SizedBox(height: 20),
            Text(
              context.tr('skin_goals'),
              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.titleDark),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final g in _goals)
                  FilterChip(
                    label: Text(context.tr(g)),
                    selected: _selected.contains(g),
                    selectedColor: AppColors.bgSoftPurple,
                    checkmarkColor: AppColors.brandPurple,
                    onSelected: (on) => setState(() => on ? _selected.add(g) : _selected.remove(g)),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _products,
              decoration: box(
                context.tr('current_products'),
                hint: context.tr('current_products_hint'),
              ),
            ),
            const SizedBox(height: 26),
            GradientButton(
              label: context.tr('save'),
              onPressed: _saving ? null : _save,
            ),
            const SizedBox(height: 26),
            if (widget.profile.hasPassword)
              ListTile(
                leading: const Icon(Icons.lock_outline_rounded, color: AppColors.brandPurple),
                title: Text(context.tr('change_password')),
                onTap: () => showChangePasswordDialog(context),
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              title: Text(
                context.tr('delete_account'),
                style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.w700),
              ),
              onTap: _delete,
            ),
          ],
        ),
      ),
    );
  }
}
