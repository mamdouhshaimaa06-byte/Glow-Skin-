import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// أي جزء من اللوجو نعرض:
/// full  = "Glowy Skin" في سطر واحد (الاستخدام العادي)
/// glowy = "Glowy" بس  /  skin = "Skin" بس (للـ Splash لأنهم بيتحركوا لوحدهم)
enum AppLogoPart { full, glowy, skin }

class AppLogo extends StatelessWidget {
  final double fontSize;
  final AppLogoPart part;

  const AppLogo({super.key, this.fontSize = 26}) : part = AppLogoPart.full;

  const AppLogo.glowy({super.key, this.fontSize = 26})
    : part = AppLogoPart.glowy;

  const AppLogo.skin({super.key, this.fontSize = 26}) : part = AppLogoPart.skin;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        // الخط والوزن من الـ Theme المركزي (Inter دايمًا)
        style: Theme.of(context).textTheme.displayLarge?.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
        children: [
          if (part != AppLogoPart.skin)
            TextSpan(
              // المسافة بتتحط بس لما الكلمتين مع بعض
              text: part == AppLogoPart.full ? 'Glowy ' : 'Glowy',
              style: const TextStyle(color: AppColors.logoGlow),
            ),
          if (part != AppLogoPart.glowy)
            const TextSpan(
              text: 'Skin',
              style: TextStyle(color: AppColors.logoSkin),
            ),
        ],
      ),
      // اللوجو إنجليزي دايمًا فبنثبّت اتجاهه
      textDirection: TextDirection.ltr,
    );
  }
}
