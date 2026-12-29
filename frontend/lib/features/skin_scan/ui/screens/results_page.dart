import 'dart:io';
import 'package:flutter/material.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';
import 'package:glow_skin/features/skin_scan/logic/models/skin_analysis_result.dart';
import 'package:glow_skin/features/skin_scan/ui/widgets/concern_markers.dart';
import 'package:glow_skin/features/skin_scan/ui/widgets/concerns_card.dart';

/// SkinScan → ResultsPage (Figma: 07 نتيجة بشرتك).
/// صورة المستخدم فوق بعرض الشاشة + علامات أكبر مشكلة عليها،
/// وتحت شيت أبيض: نوع البشرة + أعلى ٣ مشاكل + عرض الروتين / إعادة الفحص.
class ResultsPage extends StatelessWidget {
  const ResultsPage({
    super.key,
    required this.skinType,
    this.concerns = const [],
    this.image,
    this.onBack,
  });

  final String skinType;
  final List<SkinConcern> concerns;
  final File? image;
  final VoidCallback? onBack;

  void _home(BuildContext context) =>
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: LayoutBuilder(
        builder: (context, c) {
          // Figma: الصورة 390×410، والشيت بيغطي آخر 38 منها
          final photoH = c.maxWidth * 410 / 390;
          final sheetTop = photoH - 38;

          return SingleChildScrollView(
            child: Stack(
              children: [
                // ───── صورة المستخدم + العلامات ─────
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: photoH,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      image != null
                          ? Image.file(
                              image!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const _PhotoPlaceholder(),
                            )
                          : const _PhotoPlaceholder(),
                      // تفتيح خفيف فوق عشان العنوان يتقري على أي صورة
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment(0, -0.45),
                            colors: [Color(0x99F8F7FC), Color(0x00F8F7FC)],
                          ),
                        ),
                      ),
                      if (concerns.isNotEmpty)
                        ConcernMarkers(concern: concerns.first),
                    ],
                  ),
                ),

                // ───── الشيت ─────
                Padding(
                  padding: EdgeInsets.only(top: sheetTop),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (c.maxHeight - sheetTop).clamp(
                        0,
                        double.infinity,
                      ),
                    ),
                    child: _Sheet(
                      skinType: skinType,
                      concerns: concerns,
                      bottomInset: pad.bottom,
                      onRetake: () => _home(context),
                    ),
                  ),
                ),

                // ───── العنوان + الرجوع ─────
                Positioned(
                  top: pad.top + 12,
                  left: 20,
                  right: 20,
                  child: _TopRow(onBack: onBack ?? () => _home(context)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.skinType,
    required this.concerns,
    required this.bottomInset,
    required this.onRetake,
  });

  final String skinType;
  final List<SkinConcern> concerns;
  final double bottomInset;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 16 + bottomInset),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4B2E83).withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          _SkinType(skinType: skinType),
          const SizedBox(height: 18),
          ConcernsCard(concerns: concerns),
          const SizedBox(height: 22),
          GradientButton(
            label: context.tr('view_routine'),
            height: 54,
            // SkinScan ما يعرفش حاجة عن Routine: بيروح لتاب الروتين بالاسم،
            // والـ Routine module بيبني الروتين من آخر تحليل (SD-07)
            onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.home,
              (_) => false,
              arguments: const ShellArgs(
                tab: MainTab.routine,
                refreshRoutine: true,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRetake,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              child: Text(
                context.tr('retake_scan'),
                style: const TextStyle(
                  color: AppColors.accentViolet,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('disclaimer'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.subtitleGrey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GestureDetector(
              onTap: onBack,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.fieldBorder),
                ),
                child: Icon(
                  rtl
                      ? Icons.chevron_right_rounded
                      : Icons.chevron_left_rounded,
                  size: 24,
                  color: AppColors.titleDark,
                ),
              ),
            ),
          ),
          Text(
            context.tr('your_result'),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.titleDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF5CEE5), Color(0xFFFFD9B8)],
        ),
      ),
      child: Center(
        child: Icon(Icons.person_outline, size: 64, color: Colors.white),
      ),
    );
  }
}

class _SkinType extends StatelessWidget {
  const _SkinType({required this.skinType});
  final String skinType;

  String? _key(String s) {
    final v = s.toLowerCase();
    if (v.contains('oily')) return 'oily_skin';
    if (v.contains('dry')) return 'dry_skin';
    if (v.contains('comb')) return 'combination_skin';
    if (v.contains('sens')) return 'sensitive_skin';
    if (v.contains('normal')) return 'normal_skin';
    if (v.contains('unknown')) return 'unknown_skin';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final key = _key(skinType);
    return Column(
      children: [
        Text(
          context.tr('your_skin_type'),
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.titleDark,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xFFEEE8FB),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.water_drop_outlined,
                size: 15,
                color: Color(0xFF7B3FE4),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              key == null ? skinType : context.tr(key),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.titleDark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
