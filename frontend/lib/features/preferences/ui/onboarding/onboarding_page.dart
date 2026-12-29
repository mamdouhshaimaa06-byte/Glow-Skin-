import 'package:flutter/material.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/skip_button.dart';
import 'package:glow_skin/features/preferences/ui/onboarding/widgets/face_mesh_overlay.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';

/// Preferences module → Onboarding 1 (Figma: 00 البداية 1 - اعرف بشرتك).
/// كل المقاسات من الـ frame (390 × 844)، والصفحة بتتكبّر/تتصغّر على أي موبايل.
class ScanPage extends StatelessWidget {
  const ScanPage({super.key});

  static const double _w = 390;
  static const double _h = 844;

  static const _bg = Color(0xFFF8F7FC);
  static const _title = Color(0xFF1D1A2B);
  static const _skip = Color(0xFF46425C);
  static const _label = Color(0xFF3B3654);
  static const _chipBg = Color(0xFFE6DAFD);
  static const _chipText = Color(0xFF4C1D95);
  static const _iconBg = Color(0xFFEFE7FB);
  static const _purple = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: LayoutBuilder(
        builder: (context, c) {
          // الصفحة دايمًا مالية عرض الشاشة (الشيت الأبيض يوصل للطرفين).
          // لو الموبايل أطول: المسافة الزيادة بين الصورة والشيت.
          // لو أقصر شوية: الشيت بيطلع فوق طرف الصورة الشفاف.
          // لو أقصر جدًا بس: بنصغّر على الطول.
          final sw = c.maxWidth / _w, sh = c.maxHeight / _h;
          final scale = (c.maxHeight / sw) >= _h * 0.9 ? sw : sh;
          final frameH = c.maxHeight / scale;
          return FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: _w,
              height: frameH,
              child: _frame(context, frameH),
            ),
          );
        },
      ),
    );
  }

  Widget _frame(BuildContext context, double frameH) {
    return Stack(
      children: [
        // ───── الصورة (الخلفية بتاعتها شفافة) ─────
        Positioned(
          left: 13,
          top: 155.5,
          width: 349.5,
          height: 406.5,
          child: Image.asset(
            'assets/images/onboarding_face.png',
            fit: BoxFit.fill,
          ),
        ),

        // ───── شبكة الوش (بإحداثيات الـ frame) ─────
        const Positioned(
          left: 0,
          top: 0,
          width: _w,
          height: _h,
          child: IgnorePointer(child: CustomPaint(painter: FaceMeshPainter())),
        ),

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

        // ───── العنوان ─────
        PositionedDirectional(
          top: 108,
          start: 24,
          child: Text(
            context.tr('scan_your_skin'),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: _title,
              height: 1.2,
            ),
          ),
        ),

        // ───── الشيت الأبيض ─────
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: _h - 553,
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 7, 24, 0),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: _iconBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.water_drop_outlined,
                        color: _purple,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Text(
                      context.tr('oily_skin_lower'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('concerns'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _label,
                  ),
                ),
                const SizedBox(height: 8),
                // لو الكلام أعرض من المساحة (bold أو خط الموبايل أكبر)
                // الصف بيصغّر شوية بدل ما يعمل overflow
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    children: [
                      _Chip(context.tr('acne')),
                      const SizedBox(width: 8),
                      _Chip(context.tr('dark_spots')),
                      const SizedBox(width: 8),
                      _Chip(context.tr('blackheads')),
                    ],
                  ),
                ),
                const SizedBox(height: 23),
                const Center(child: _Dashes(active: 0)),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 2),
                  child: GradientButton(
                    label: context.tr('next'),
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.onboarding2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ScanPage._chipBg,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: ScanPage._chipText,
        ),
      ),
    );
  }
}

/// المؤشر: ٣ شرط، المختارة بنفسجي غامق (Figma)
class _Dashes extends StatelessWidget {
  const _Dashes({required this.active});
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return Container(
          width: 24,
          height: 5,
          margin: const EdgeInsets.symmetric(horizontal: 26),
          decoration: BoxDecoration(
            color: i == active
                ? ScanPage._purple
                : const Color(0xFFC39BF7).withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}
