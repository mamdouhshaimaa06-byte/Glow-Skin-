import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/localization/locale_provider.dart';
import 'package:glow_skin/core/widgets/app_background.dart';
import 'package:glow_skin/core/widgets/app_logo.dart';
import 'package:glow_skin/core/widgets/gradient_button.dart'; // 👈 ضفنا الزرار الموحد
import 'package:glow_skin/features/home/presentation/widgets/home_nav_bar.dart';
import 'package:glow_skin/features/routine/presentation/screens/product_details_page.dart';
import 'package:provider/provider.dart';
import '../../data/datasources/routine_local_datasource.dart';
import '../../data/repositories/routine_repository_impl.dart';
import '../../domain/usecases/get_routine_steps.dart';
import '../controllers/routine_controller.dart';
import '../widgets/routine_step_card.dart';

class RoutinePage extends StatelessWidget {
  const RoutinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RoutineController(
        getRoutineSteps: GetRoutineSteps(
          RoutineRepositoryImpl(RoutineLocalDataSource()),
        ),
      ),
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

  String _t(String key) =>
      AppStrings.get(key, context.read<LocaleProvider>().languageCode);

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

                _buildSegmentToggle(),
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
                    _buildPageDashes(),
                  ],
                ),
                const SizedBox(height: 14),

                if (controller.isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  ...List.generate(controller.steps.length, (i) {
                    final step = controller.steps[i];
                    return RoutineStepCard(
                      step: step,
                      onToggle: () => controller.toggleStep(i),
                      onViewProduct: () {
                        final product = RoutineLocalDataSource().getProduct(
                          step.productType,
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailsPage(product: product),
                          ),
                        );
                      },
                    );
                  }),

                const SizedBox(height: 32),

                // 👇 استخدمنا الزرار الموحد من الـ Core
                GradientButton(
                  label: context.tr('save_my_routine_btn'),
                  onPressed: () async {
                    await controller.save();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_t('routine_saved_toast')),
                        backgroundColor: AppColors.brandPurple,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
            child: HomeNavBar(
              currentIndex: 1,
              onTap: (i) {
                if (i == 0) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/home',
                    (route) => false,
                  );
                } else if (i == 2) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(_t('progress_soon'))));
                } else if (i == 3) {
                  Navigator.pushNamed(context, '/profile');
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentToggle() {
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
          _buildTab(context.tr('morning'), Icons.wb_sunny_outlined, 0),
          _buildTab(context.tr('evening'), Icons.nightlight_round, 1),
        ],
      ),
    );
  }

  Widget _buildTab(String label, IconData icon, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _selectedTab = index),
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

  Widget _buildPageDashes() {
    return Row(
      children: List.generate(3, (i) {
        final active = i == 0;
        return Container(
          margin: const EdgeInsetsDirectional.only(start: 4),
          width: 18,
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: active
                ? AppColors.brandPurple
                : AppColors.mutedLilac.withValues(alpha: 0.4),
          ),
        );
      }),
    );
  }
}
