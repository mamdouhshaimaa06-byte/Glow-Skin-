import 'dart:io';
import 'package:flutter/material.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';
import 'package:glow_skin/shared/widgets/soft_background.dart';
import 'package:glow_skin/features/skin_scan/logic/models/skin_analysis_result.dart';
import 'package:glow_skin/features/skin_scan/ui/widgets/concerns_card.dart';

/// SkinScan → ResultsPage (Figma: نتيجة بشرتك).
/// الصورة + نوع البشرة + أعلى ٣ مشاكل + عرض الروتين / إعادة الفحص.
class ResultsPage extends StatelessWidget {
  const ResultsPage({
    super.key,
    required this.skinType,
    this.concerns = const [],
    this.image,
  });

  final String skinType;
  final List<SkinConcern> concerns;
  final File? image;

  void _home(BuildContext context) =>
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SoftBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              children: [
                _TopRow(onBack: () => _home(context)),
                const SizedBox(height: 28),
                _PhotoFrame(image: image),
                const SizedBox(height: 16),
                _SkinType(skinType: skinType),
                const SizedBox(height: 18),
                ConcernsCard(concerns: concerns),
                const SizedBox(height: 28),
                GradientButton(
                  label: context.tr('view_routine'),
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
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: () => _home(context),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
                    child: Text(
                      context.tr('retake_scan'),
                      style: const TextStyle(
                        color: Color(0xFF8B4CEF),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('disclaimer'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF5F5975), fontSize: 13),
                ),
              ],
            ),
          ),
        ),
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
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onBack,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    rtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
                    size: 26,
                    color: const Color(0xFF1E1B3A),
                  ),
                ),
              ),
            ),
          ),
          Text(
            context.tr('your_result'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E1B3A),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoFrame extends StatelessWidget {
  const _PhotoFrame({this.image});
  final File? image;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 192,
      height: 212,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFF5CEE5)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFED4880).withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: image != null
            ? Image.file(
                image!,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.3),
                errorBuilder: (_, __, ___) => const _PhotoPlaceholder(),
              )
            : const _PhotoPlaceholder(),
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
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1E1B3A),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.water_drop_outlined, size: 20, color: Color(0xFF8B4CEF)),
            const SizedBox(width: 6),
            Text(
              key == null ? skinType : context.tr(key),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E1B3A),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
