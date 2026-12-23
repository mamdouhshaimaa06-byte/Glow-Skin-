import 'dart:io';
import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/services/api_service.dart';
import 'package:glow_skin/core/widgets/app_background.dart';
import 'package:glow_skin/core/widgets/app_logo.dart';
import 'package:glow_skin/core/widgets/gradient_button.dart';
import 'package:glow_skin/features/personalization/presentation/screens/questions_flow_screen.dart';
import 'package:glow_skin/core/navigation/app_routes.dart';
import 'package:glow_skin/features/scan/domain/entities/skin_analysis_result.dart';
import 'package:glow_skin/features/scan/presentation/widgets/concerns_card.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({
    super.key,
    this.score = 85,
    this.scoreLabel = 'Excellent',
    this.skinType = 'Oily Skin',
    this.skinMatch = 94,
    this.scannedAt = 'Scanned today \u2022 9:41 AM',
    this.avatar,
    this.concerns = const [],
    this.onViewRoutine,
    this.onRetake,
    this.onShare,
    this.image,
  });

  final int score;
  final String scoreLabel;
  final String skinType;
  final int skinMatch;
  final String scannedAt;
  final ImageProvider? avatar;
  final List<SkinConcern> concerns;
  final VoidCallback? onViewRoutine;
  final VoidCallback? onRetake;
  final VoidCallback? onShare;
  final File? image;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: [
                if (!isRtl) ...[
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppLogo(fontSize: 24),
                  ),
                  const SizedBox(height: 16),
                ],
                _TopRow(
                  onBack: () =>
                      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false),
                ),
                const SizedBox(height: 22),
                _PhotoFrame(image: image),
                const SizedBox(height: 20),

                // 👇 التعديل: بنمرر match كمان
                _SkinType(skinType: skinType, match: skinMatch),

                const SizedBox(height: 22),
                ConcernsCard(concerns: concerns),
                const SizedBox(height: 24),

                GradientButton(
                  label: context.tr('view_routine'),
                  onPressed:
                      onViewRoutine ??
                      () async {
                        final hasSeen = await ApiService.hasSeenQuestions();
                        if (!context.mounted) return;

                        if (hasSeen) {
                          final result = await ApiService.generateRoutine(
                            skinType: skinType,
                            concerns: concerns
                                .map((c) => c.name.toLowerCase())
                                .toList(),
                          );
                          if (!context.mounted) return;

                          if (result['success']) {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              AppRoutes.home,
                              (route) => false,
                              arguments: MainTab.routine,
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result['error'] ??
                                      'Failed to generate routine',
                                ),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuestionsFlowScreen(
                                skinType: skinType,
                                concerns: concerns
                                    .map((c) => c.name.toLowerCase())
                                    .toList(),
                                onFinish: (answers) async {
                                  await ApiService.setQuestionsSeen();
                                  if (!context.mounted) return;

                                  final result =
                                      await ApiService.generateRoutine(
                                        skinType: skinType,
                                        concerns: concerns
                                            .map((c) => c.name.toLowerCase())
                                            .toList(),
                                      );
                                  if (!context.mounted) return;

                                  if (result['success']) {
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      AppRoutes.home,
                                      (route) => false,
                                      arguments: MainTab.routine,
                                    );
                                  }
                                },
                              ),
                            ),
                          );
                        }
                      },
                ),

                const SizedBox(height: 14),
                GestureDetector(
                  onTap:
                      onRetake ??
                      () => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 12,
                    ),
                    child: Text(
                      context.tr('retake_scan'),
                      style: const TextStyle(
                        color: AppColors.scanRetakeColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr('disclaimer'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.scanTaglineColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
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
    return SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GestureDetector(
              onTap: onBack,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandPurple.withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 16,
                  color: AppColors.scanInk,
                ),
              ),
            ),
          ),
          Text(
            context.tr('your_result'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.scanInk,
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
      width: 210,
      height: 232,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.scanFrameBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withValues(alpha: 0.25),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox.expand(
          child: image != null
              ? Image.file(
                  image!,
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.3),
                  errorBuilder: (_, __, ___) => const _PhotoPlaceholder(),
                )
              : const _PhotoPlaceholder(),
        ),
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.scanPhotoPlaceholderBg,
      child: Icon(
        Icons.person_outline,
        size: 64,
        color: AppColors.scanPhotoPlaceholderIcon,
      ),
    );
  }
}

class _SkinType extends StatelessWidget {
  // 👇 التعديل: ضفنا match
  const _SkinType({required this.skinType, required this.match});
  final String skinType;
  final int match;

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
            fontWeight: FontWeight.w700,
            color: AppColors.scanInk,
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
                color: AppColors.scanChipBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.water_drop_outlined,
                size: 15,
                color: AppColors.scanRetakeColor,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              key == null ? skinType : context.tr(key),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.scanInk,
              ),
            ),
            // 👇 التعديل: نعرض الـ match chip جنب نوع البشرة
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.brandPurple.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${context.digits(match)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandPurple,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
