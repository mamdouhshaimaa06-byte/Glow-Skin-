import 'package:flutter/material.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/skip_button.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';

/// Preferences module → Onboarding 2 (Figma: 00 البداية 2 - روتينك).
/// كل المقاسات من الـ frame (390 × 844)، زي الصفحة الأولى.
class OnboardingPageTwo extends StatelessWidget {
  const OnboardingPageTwo({super.key});

  static const double _w = 390;
  static const double _h = 844;

  static const _title = Color(0xFF1E1B3A);
  static const _skip = Color(0xFF1A1920);
  static const _label = Color(0xFF6B6788);
  static const _labelActive = Color(0xFF4B3A8C);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: LayoutBuilder(
        builder: (context, c) {
          // نفس طريقة الصفحة الأولى: مالية العرض، والطول الزيادة بيروح
          // للمسافة فوق الزرار. لو الموبايل قصير جدًا بس، بنصغّر على الطول.
          final sw = c.maxWidth / _w, sh = c.maxHeight / _h;
          final scale = (c.maxHeight / sw) >= _h * 0.9 ? sw : sh;
          final frameH = c.maxHeight / scale;
          return FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(width: _w, height: frameH, child: _frame(context)),
          );
        },
      ),
    );
  }

  Widget _frame(BuildContext context) {
    return Stack(
      children: [
        // ───── اللوجو + تخطي ─────
        PositionedDirectional(
          top: 68,
          start: 24,
          end: 24,
          child: Row(
            children: [
              const AppLogo(fontSize: 24),
              const Spacer(),
              const OnboardingSkipButton(),
            ],
          ),
        ),

        // ───── كارت المنتجات (صورة من Figma بالظبط) ─────
        Positioned(
          left: 20,
          top: 170,
          width: 350,
          height: 314,
          child: Image.asset(
            'assets/images/onboarding_products.png',
            fit: BoxFit.fill,
          ),
        ),

        // ───── أسماء الخطوات تحت الرف (كلام حقيقي عشان يتترجم) ─────
        Positioned(
          left: 40,
          right: 40,
          top: 444,
          child: Row(
            textDirection: Directionality.of(context),
            children: [
              Expanded(child: _ShelfLabel(context.tr('shelf_cleanse'))),
              Expanded(
                child: _ShelfLabel(context.tr('shelf_treat'), active: true),
              ),
              Expanded(child: _ShelfLabel(context.tr('shelf_restore'))),
            ],
          ),
        ),

        // ───── العنوان ─────
        PositionedDirectional(
          top: 488,
          start: 24,
          child: Text(
            context.tr('onb2_title'),
            style: const TextStyle(
              fontSize: 32,
              height: 1.1,
              fontWeight: FontWeight.w800,
              color: _title,
            ),
          ),
        ),

        // ───── الوصف (اسم التطبيق بألوانه) ─────
        PositionedDirectional(
          top: 584,
          start: 24,
          end: 24,
          child: Text.rich(
            TextSpan(
              style: const TextStyle(
                fontSize: 17,
                height: 1.45,
                color: Colors.black,
              ),
              children: [
                TextSpan(text: context.tr('onb2_desc_before')),
                const WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: AppLogo(fontSize: 18),
                  ),
                ),
                TextSpan(text: context.tr('onb2_desc_after')),
              ],
            ),
          ),
        ),

        // ───── المؤشر + الزرار (لازقين تحت) ─────
        Positioned(
          left: 24,
          right: 24,
          bottom: 53,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 27),
              GradientButton(
                label: context.tr('next'),
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.onboarding3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ShelfLabel extends StatelessWidget {
  const _ShelfLabel(this.text, {this.active = false});
  final String text;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13,
        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
        color: active
            ? OnboardingPageTwo._labelActive
            : OnboardingPageTwo._label,
      ),
    );
  }
}
