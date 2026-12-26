import 'package:flutter/material.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:provider/provider.dart';

/// Preferences module → UI: LanguageSwitcher (FR-23, SD-15).
/// اللغة بتتغير في التطبيق كله على طول من غير restart، وبتتحفظ على الموبايل.
class LanguageSwitcherPage extends StatelessWidget {
  const LanguageSwitcherPage({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();

    Widget option(String code, String label) {
      final selected = locale.languageCode == code;
      return Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.titleDark),
          ),
          trailing: Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
            color: AppColors.brandPurple,
          ),
          onTap: () => context.read<LocaleProvider>().changeLocale(code),
        ),
      );
    }

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: AppColors.titleDark,
          title: Text(context.tr('choose_language')),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              option('ar', 'العربية'),
              const SizedBox(height: 12),
              option('en', 'English'),
            ],
          ),
        ),
      ),
    );
  }
}
