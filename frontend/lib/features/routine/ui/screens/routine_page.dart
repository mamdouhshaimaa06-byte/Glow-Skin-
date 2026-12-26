import 'package:flutter/material.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';
import 'package:glow_skin/features/product/ui/screens/product_details_page.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/features/routine/logic/routine_controller.dart';
import 'package:glow_skin/features/routine/ui/widgets/routine_step_card.dart';

class RoutinePage extends StatelessWidget {
  const RoutinePage({super.key, this.regenerate = false});

  /// true بعد تحليل جديد: نبني الروتين من آخر تحليل
  final bool regenerate;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoutineController(regenerate: regenerate),
      child: const _RoutineView(),
    );
  }
}

class _RoutineView extends StatefulWidget {
  const _RoutineView();

  @override
  State<_RoutineView> createState() => _RoutineViewState();
}

class _RoutineViewState extends State<_RoutineView> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RoutineController>();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppLogo(fontSize: 24),
                const SizedBox(height: 10),
                Text(
                  context.tr('your_skin_routine_title'),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.titleDark,
                  ),
                ),
                const SizedBox(height: 16),

                _buildSegmentToggle(controller),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Text(
                      context
                          .tr('steps_done_today')
                          .replaceAll(
                            '{done}',
                            context.digits(controller.completedCount),
                          )
                          .replaceAll(
                            '{total}',
                            context.digits(controller.steps.length),
                          ),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.labelPurple,
                      ),
                    ),
                    const Spacer(),
                    _buildStepDashes(controller),
                  ],
                ),
                const SizedBox(height: 14),

                if (controller.isLoading)
                  const Center(child: CircularProgressIndicator())
                else if (controller.needsScan)
                  _NeedsScan(
                    onScan: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.home,
                      (route) => false,
                    ),
                  )
                else
                  ...List.generate(controller.steps.length, (i) {
                    final step = controller.steps[i];
                    return RoutineStepCard(
                      step: step,
                      onToggle: () => controller.toggleStep(i),
                      onViewProduct: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailsPage(product: step.product),
                          ),
                        );
                      },
                    );
                  }),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentToggle(RoutineController controller) {
    return Container(
      height: 46,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTab(
            context.tr('morning'),
            Icons.wb_sunny_outlined,
            0,
            controller,
          ),
          _buildTab(
            context.tr('evening'),
            Icons.nightlight_round,
            1,
            controller,
          ),
        ],
      ),
    );
  }

  Widget _buildTab(
    String label,
    IconData icon,
    int index,
    RoutineController controller,
  ) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() => _selectedTab = index);
          controller.changePeriod(index == 0 ? 'morning' : 'evening');
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: isSelected ? AppColors.primaryGradient : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? AppColors.surface : AppColors.labelPurple,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? AppColors.surface : AppColors.labelPurple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// شَرطة لكل خطوة، والملوّنة = الخطوات اللي اتعملت (Figma)
  Widget _buildStepDashes(RoutineController controller) {
    return Row(
      children: List.generate(controller.steps.length, (i) {
        final done = i < controller.completedCount;
        return Container(
          margin: const EdgeInsetsDirectional.only(start: 6),
          width: 26,
          height: 4,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: done ? null : const Color(0xFFE4DCF5),
            gradient: done
                ? const LinearGradient(colors: [Color(0xFF8B4CEF), Color(0xFFED4880)])
                : null,
          ),
        );
      }),
    );
  }
}

/// SD-07 alt: مفيش تحليل لسه → السيرفر رجّع no_analysis
class _NeedsScan extends StatelessWidget {
  const _NeedsScan({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          const Icon(Icons.face_retouching_natural, size: 56, color: AppColors.brandPurple),
          const SizedBox(height: 14),
          Text(
            context.tr('routine_needs_scan_title'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.titleDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('routine_needs_scan_msg'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.labelPurple),
          ),
          const SizedBox(height: 20),
          GradientButton(label: context.tr('routine_needs_scan_btn'), onPressed: onScan),
        ],
      ),
    );
  }
}
