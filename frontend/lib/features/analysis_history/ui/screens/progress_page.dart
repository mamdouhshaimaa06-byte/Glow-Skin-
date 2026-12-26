import 'package:flutter/material.dart';
import 'package:glow_skin/features/analysis_history/logic/history_controller.dart';
import 'package:glow_skin/features/analysis_history/logic/models/progress.dart';
import 'package:glow_skin/features/analysis_history/ui/screens/analysis_history_page.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/history_format.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/skin_progress_chart.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/score_circle.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';

/// Figma: "تقدم بشرتك" — tab التقدم (SD-09)
class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  ProgressSummary? _summary;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    final s = await ProgressCalculator.load();
    if (!mounted) return;
    setState(() {
      _summary = s;
      _failed = s == null;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: _load,
            color: AppColors.brandPurple,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppLogo(fontSize: 22),
                ),
                const SizedBox(height: 14),
                Text(
                  context.tr('progress_title'),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.titleDark,
                  ),
                ),
                const SizedBox(height: 18),
                ..._body(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _body() {
    if (_loading) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(child: CircularProgressIndicator(color: AppColors.brandPurple)),
        ),
      ];
    }
    if (_failed) {
      return [
        _Message(
          icon: Icons.wifi_off_rounded,
          title: context.tr('err_server_title'),
          message: context.tr('err_server_msg'),
          button: context.tr('try_again'),
          onPressed: _load,
        ),
      ];
    }
    final s = _summary!;
    if (s.isEmpty) {
      return [
        _Message(
          icon: Icons.insights_rounded,
          title: context.tr('no_analyses_title'),
          message: context.tr('no_analyses_msg'),
          button: context.tr('routine_needs_scan_btn'),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.home,
            (route) => false,
          ),
        ),
      ];
    }

    final latest = s.latest!;
    final shown = s.points.length > 6
        ? s.points.sublist(s.points.length - 6)
        : s.points;

    return [
      // ───── 1. نتيجة بشرتك ─────
      _Card(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('your_skin_score'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.titleDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('scanned_on').replaceAll('{date}', context.fullDate(latest.date)),
                    style: const TextStyle(fontSize: 13, color: AppColors.hint),
                  ),
                  const SizedBox(height: 10),
                  if (s.changeFromPrevious != null)
                    _ChangeChip(change: s.changeFromPrevious!),
                ],
              ),
            ),
            ScoreCircle(
              score: latest.score,
              label: context.digits(latest.score),
              caption: context.tr('out_of_100'),
              size: 104,
              stroke: 11,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      // ───── 2. تطوّر نتيجة بشرتك ─────
      _Card(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFFED4880), Color(0xFF8B4CEF)]),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('score_trend'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Icon(Icons.calendar_month_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    context.digits(latest.date.year),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
              child: shown.length < 2
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        context.tr('chart_need_two'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.hint),
                      ),
                    )
                  : SkinProgressChart(
                      yLabels: [for (final v in [0, 25, 50, 75, 100]) context.digits(v)],
                      points: [
                        for (final p in shown)
                          ChartPoint(
                            score: p.score,
                            xLabel: context.digits(p.date.day),
                            bubble:
                                '${context.digits(p.date.day)} ${context.monthName(p.date)} · ${context.tr('n_points').replaceAll('{n}', context.digits(p.score))}',
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),

      // ───── 3. المشاكل اللي قلّت ─────
      if (s.improvedConcerns.isNotEmpty) ...[
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [Color(0xFFED4880), Color(0xFF8B4CEF)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final key in s.improvedConcerns)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr('concern_improved').replaceAll('{name}', context.concernName(key)),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],

      // ───── 4. سجل تحليلات البشرة ─────
      _Card(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AnalysisHistoryPage()),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.bgSoftPurple,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.history_rounded, color: AppColors.brandPurple),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('history_title'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.titleDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context
                        .tr('history_summary')
                        .replaceAll('{n}', context.digits(s.total))
                        .replaceAll('{date}', context.fullDate(latest.date)),
                    style: const TextStyle(fontSize: 12.5, color: AppColors.hint),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.titleDark),
          ],
        ),
      ),
    ];
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(18), this.onTap});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shadowColor: AppColors.shadowPurple,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _ChangeChip extends StatelessWidget {
  const _ChangeChip({required this.change});

  final int change;

  @override
  Widget build(BuildContext context) {
    final color = changeColor(change);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (change != 0)
            Icon(
              change > 0 ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded,
              color: color,
              size: 22,
            ),
          Text(
            context.changeText(change),
            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.title,
    required this.message,
    required this.button,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 50),
      child: Column(
        children: [
          Icon(icon, size: 56, color: AppColors.brandPurple),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.titleDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.labelPurple),
          ),
          const SizedBox(height: 20),
          GradientButton(label: button, onPressed: onPressed),
        ],
      ),
    );
  }
}
