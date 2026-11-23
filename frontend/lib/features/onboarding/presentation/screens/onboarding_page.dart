import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/widgets/app_logo.dart';
import 'package:glow_skin/core/widgets/gradient_button.dart';
import 'package:glow_skin/features/onboarding/presentation/widgets/face_mesh_overlay.dart';

class ScanPage extends StatelessWidget {
  const ScanPage({super.key, this.onNext, this.onSkip});

  final VoidCallback? onNext;
  final VoidCallback? onSkip;

  // Design frame (same as the Figma frame)
  static const double _designW = 390;
  static const double _designH = 844;
  static const double _imageH = 570;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE3D1EE), Color(0xFFF9F4F9)],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            final scaleW = c.maxWidth / _designW;
            final scaleH = c.maxHeight / _designH;
            final scale = scaleW < scaleH ? scaleW : scaleH;
            final frameH = c.maxHeight / scale;

            return Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: _designW,
                  height: frameH,
                  child: _buildFrame(context),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFrame(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Stack(
      children: [
        // Face image + mesh
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: _imageH,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/girl.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
              const CustomPaint(painter: FaceMeshPainter()),
            ],
          ),
        ),

        // Header
        Positioned(
          top: 52,
          left: 24,
          right: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AppLogo(fontSize: 26),
                  GestureDetector(
                    onTap: onSkip,
                    child: Text(
                      context.tr('skip'),
                      style: textTheme.labelMedium?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.titleDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                context.tr('scan_your_skin'),
                style: textTheme.headlineMedium,
              ),
            ],
          ),
        ),

        // Bottom sheet
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 50),
            decoration: const BoxDecoration(
              color: AppColors.scanSheetBg, // 👈 لون خلفية الشيت (من AppColors)
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: AppColors.scanIconBg, // 👈 لون خلفية القطرة
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.water_drop_outlined,
                        color: AppColors.scanIconColor, // 👈 لون أيقونة القطرة
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text(
                      context.tr('oily_skin_lower'),
                      style: textTheme.titleLarge,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  context.tr('concerns'),
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.hint,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _ConcernChip(context.tr('acne')),
                      const SizedBox(width: 8),
                      _ConcernChip(context.tr('dark_spots')),
                      const SizedBox(width: 8),
                      _ConcernChip(context.tr('blackheads')),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Center(child: _PageDots(activeIndex: 0)),
                const SizedBox(height: 22),
                GradientButton(
                  label: context.tr('next'),
                  onPressed: () => Navigator.pushNamed(context, '/onboarding2'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ConcernChip extends StatelessWidget {
  const _ConcernChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.scanChipBg, // 👈 لون خلفية الكارت
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.scanChipText, // 👈 لون نص الكارت
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.activeIndex, this.count = 3});
  final int activeIndex;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        return Container(
          width: 26,
          height: 4,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: i == activeIndex
                ? AppColors.accentMauve
                : AppColors.mutedLilac,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
