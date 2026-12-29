import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:glow_skin/features/analysis_history/logic/history_controller.dart';
import 'package:glow_skin/features/analysis_history/logic/models/progress.dart';
import 'package:glow_skin/features/analysis_history/ui/screens/analysis_history_page.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/history_format.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/score_circle.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/skin_progress_chart.dart';
import 'package:glow_skin/features/routine/logic/routine_summary.dart';
import 'package:glow_skin/features/skin_scan/logic/models/skin_analysis_result.dart';
import 'package:glow_skin/features/skin_scan/ui/widgets/concerns_card.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/gradient_button.dart';

/// Figma: "صفحة التقدم 6 - قبل أول تحليل" و "صفحة التقدم 7 - بعد أول تحليل" — tab التقدم (SD-09)
///
/// - قبل أي تحليل: كارت "ابدأ أول تحليل" + رسم فاضي + "كيف يعمل التحليل؟"
/// - بعد التحليل: النتيجة بصورة المستخدمة + الرسم + مشاكل آخر تحليل + السجل + كارت الروتين
class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  ProgressSummary? _summary;
  bool _loading = true;
  bool _failed = false;

  /// صورة آخر تحليل (بتيجي بعد الصفحة عشان ما تأخرهاش)
  Uint8List? _photo;

  /// آخر 7 أيام في الروتين (الأقدم الأول)
  List<bool> _week = const [];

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
    if (s == null || s.isEmpty) return;

    // الصورة والروتين في نفس الوقت (PERF)
    final extra = await Future.wait([
      ProgressCalculator.loadPhoto(s.latestEntry?.photoId),
      RoutineSummaryLoader.loadWeek(),
    ]);
    if (!mounted) return;
    setState(() {
      _photo = extra[0] as Uint8List?;
      _week = extra[1] as List<bool>;
    });
  }

  void _goToTab(int tab) => Navigator.pushNamedAndRemoveUntil(
    context,
    AppRoutes.home,
    (route) => false,
    arguments: tab,
  );

  void _startScan() => _goToTab(MainTab.home);

  @override
  Widget build(BuildContext context) {
    final s = _summary;
    final hasData = s != null && !s.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.historyBg,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _load,
          color: AppColors.historyAccent,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
            children: [
              SizedBox(
                height: 42,
                child: Row(
                  children: [
                    Text(
                      context.tr('progress_title'),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.historyInk,
                      ),
                    ),
                    const Spacer(),
                    if (hasData) _NewScanPill(onTap: _startScan),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ..._body(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body() {
    if (_loading && _summary == null) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.historyAccent),
          ),
        ),
      ];
    }
    if (_failed) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 52,
                color: AppColors.historyAccent,
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('err_server_title'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.historyInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('err_server_msg'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.historyMuted,
                ),
              ),
              const SizedBox(height: 18),
              GradientButton(
                label: context.tr('try_again'),
                onPressed: _load,
                height: 52,
              ),
            ],
          ),
        ),
      ];
    }

    final s = _summary!;
    if (s.isEmpty) return _emptyState();
    return _dataState(s);
  }

  // ───────────── قبل أول تحليل ─────────────
  List<Widget> _emptyState() => [
    _StartCard(onStart: _startScan),
    const SizedBox(height: 16),
    const _EmptyTrendCard(),
    const SizedBox(height: 28),
    _SectionTitle(context.tr('how_it_works')),
    const SizedBox(height: 8),
    Row(
      children: [
        _HowCard(
          icon: Icons.photo_camera_outlined,
          label: context.tr('how_photo'),
        ),
        const SizedBox(width: 9),
        _HowCard(
          icon: Icons.center_focus_weak_rounded,
          label: context.tr('how_analyze'),
        ),
        const SizedBox(width: 9),
        _HowCard(
          icon: Icons.trending_up_rounded,
          label: context.tr('how_track'),
        ),
      ],
    ),
  ];

  // ───────────── بعد أول تحليل ─────────────
  List<Widget> _dataState(ProgressSummary s) {
    final latest = s.latest!;
    final shown = s.points.length > 6
        ? s.points.sublist(s.points.length - 6)
        : s.points;
    final concerns = s.latestEntry?.concerns ?? const <SkinConcern>[];

    return [
      _ScoreCard(
        score: latest.score,
        photo: _photo,
        change: s.changeFromPrevious,
      ),
      const SizedBox(height: 16),
      _Card(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(context.tr('progress_trend_title')),
            const SizedBox(height: 26),
            SkinProgressChart(
              yLabels: [
                for (final v in [0, 25, 50, 75, 100]) context.digits(v),
              ],
              scoreLabel: context.digits(latest.score),
              bubbleTitle: context.tr('journey_start_title'),
              bubbleText: context.tr('journey_start_sub'),
              points: [
                for (final p in shown)
                  ChartPoint(
                    score: p.score,
                    day: context.digits(p.date.day),
                    month: context.monthName(p.date),
                    year: context.digits(p.date.year),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 23),
      _SectionTitle(context.tr('your_skin_concerns')),
      const SizedBox(height: 8),
      _ConcernsGrid(concerns: concerns),
      const SizedBox(height: 16),
      _HistoryCard(
        total: s.total,
        onTap: () =>
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AnalysisHistoryPage()),
            ).then((_) {
              if (mounted) _load();
            }),
      ),
      const SizedBox(height: 16),
      _RoutineBanner(week: _week, onStart: () => _goToTab(MainTab.routine)),
    ];
  }
}

// ═════════════════════════ الأجزاء المشتركة ═════════════════════════

/// كارت أبيض بحدود رمادي وظل خفيف
class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 24,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: const BorderSide(color: AppColors.historyCardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w800,
      color: AppColors.historyInk,
    ),
  );
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w800,
      color: AppColors.historyInk,
    ),
  );
}

/// دايرة بنفسجي فاتح فيها أيقونة
class _IconCircle extends StatelessWidget {
  const _IconCircle({required this.icon, this.size = 40, this.iconSize = 20});

  final IconData icon;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: AppColors.progressIconBg,
      shape: BoxShape.circle,
    ),
    child: Icon(icon, size: iconSize, color: AppColors.historyAccent),
  );
}

/// زرار متدرج على شكل كبسولة (تحليل جديد / ابدأ روتين اليوم)
class _GradientPill extends StatelessWidget {
  const _GradientPill({
    required this.label,
    required this.onTap,
    required this.width,
    required this.height,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final double width;
  final double height;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        gradient: AppColors.subscribeGradient,
        shape: StadiumBorder(),
      ),
      child: Material(
        color: Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            width: width,
            height: height,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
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

class _NewScanPill extends StatelessWidget {
  const _NewScanPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _GradientPill(
    label: context.tr('new_scan'),
    icon: Icons.center_focus_weak_rounded,
    width: 120,
    height: 42,
    onTap: onTap,
  );
}

// ═════════════════════════ قبل أول تحليل ═════════════════════════

class _StartCard extends StatelessWidget {
  const _StartCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 19),
      child: Column(
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: CustomPaint(
              painter: _DashedCirclePainter(),
              child: const Icon(
                Icons.center_focus_weak_rounded,
                size: 40,
                color: AppColors.historyAccent,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('progress_start_title'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.historyInk,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('progress_start_sub'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.historyMuted),
          ),
          const SizedBox(height: 15),
          GradientButton(
            label: context.tr('progress_start_btn'),
            onPressed: onStart,
            height: 52,
          ),
        ],
      ),
    );
  }
}

/// دايرة بنفسجي فاتح بحدود متقطعة
class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas.drawCircle(c, r, Paint()..color = AppColors.progressIconBg);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = AppColors.progressDashed;
    const dash = 5.5, gap = 5.0;
    final rect = Rect.fromCircle(center: c, radius: r - 1);
    final count = (2 * math.pi * (r - 1) / (dash + gap)).floor();
    final step = 2 * math.pi / count;
    final sweep = step * dash / (dash + gap);
    for (var i = 0; i < count; i++) {
      canvas.drawArc(rect, i * step, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => false;
}

/// "تطور نتيجتك" قبل أي تحليل: رسم شكلي متقطع
class _EmptyTrendCard extends StatelessWidget {
  const _EmptyTrendCard();

  @override
  Widget build(BuildContext context) {
    return _Card(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 21),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardTitle(context.tr('progress_trend_title')),
          const SizedBox(height: 30),
          SizedBox(
            height: 100,
            width: double.infinity,
            child: CustomPaint(
              painter: _PlaceholderChartPainter(
                rtl: Directionality.of(context) == TextDirection.rtl,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Text(
              context.tr('progress_chart_hint'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.profileText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderChartPainter extends CustomPainter {
  _PlaceholderChartPainter({required this.rtl});

  final bool rtl;

  // من Figma: مكان النقط (x من عرض الرسم، y بالبيكسل) والخط طالع مع الوقت
  static const _pts = [
    Offset(264 / 302, 90),
    Offset(207.5 / 302, 76),
    Offset(151 / 302, 56),
    Offset(94.5 / 302, 38),
    Offset(38 / 302, 28),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.chartGrid
      ..strokeWidth = 1;
    for (final y in const [12.0, 54.0, 96.0]) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // في العربي الأقدم يمين، وفي الإنجليزي شمال
    final pts = [
      for (final p in _pts) Offset((rtl ? p.dx : 1 - p.dx) * size.width, p.dy),
    ];

    final line = Paint()
      ..color = AppColors.progressDashed
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i], b = pts[i + 1];
      final len = (b - a).distance;
      final dir = (b - a) / len;
      for (var t = 0.0; t < len; t += 9.5) {
        canvas.drawLine(a + dir * t, a + dir * math.min(t + 2.2, len), line);
      }
    }

    final fill = Paint()..color = Colors.white;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = AppColors.progressDashed;
    for (final p in pts) {
      canvas.drawCircle(p, 5.5, fill);
      canvas.drawCircle(p, 5.5, ring);
    }
  }

  @override
  bool shouldRepaint(_PlaceholderChartPainter old) => old.rtl != rtl;
}

class _HowCard extends StatelessWidget {
  const _HowCard({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: _Card(
        radius: 20,
        padding: const EdgeInsets.fromLTRB(6, 12, 6, 14),
        child: Column(
          children: [
            _IconCircle(icon: icon),
            const SizedBox(height: 14),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.historyInk,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════ بعد أول تحليل ═════════════════════════

/// النتيجة + صورة المستخدمة جوه دايرة الدرجة
class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.score,
    required this.photo,
    required this.change,
  });

  final int score;
  final Uint8List? photo;

  /// null = أول تحليل
  final int? change;

  String _labelKey() {
    if (score >= 80) return 'score_excellent';
    if (score >= 60) return 'score_good';
    if (score >= 40) return 'score_fair';
    return 'score_care';
  }

  @override
  Widget build(BuildContext context) {
    final change = this.change;

    return _Card(
      padding: const EdgeInsetsDirectional.fromSTEB(21, 20, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('your_skin_score'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.historyMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      context.digits(score),
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: AppColors.historyInk,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.tr('out_of_100'),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.historyMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr(_labelKey()),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.historyInk,
                  ),
                ),
                const SizedBox(height: 4),
                if (change == null)
                  Text(
                    context.tr('first_scan_note'),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.historyAccent,
                    ),
                  )
                else
                  Row(
                    children: [
                      if (change != 0) ...[
                        Icon(
                          change > 0
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 15,
                          color: changeColor(change),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Flexible(
                        child: Text(
                          context.changeText(change),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: changeColor(change),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 118,
            height: 118,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ScoreCircle(
                  score: score,
                  label: '',
                  size: 118,
                  stroke: 7,
                  trackColor: AppColors.scoreTrack,
                  color: AppColors.scoreRing,
                ),
                ClipOval(
                  child: SizedBox(
                    width: 102,
                    height: 102,
                    child: photo != null
                        ? Image.memory(
                            photo!,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          )
                        : const ColoredBox(
                            color: AppColors.progressIconBg,
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 44,
                              color: AppColors.historyAccent,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// مشاكل آخر تحليل: كارتين في كل سطر
class _ConcernsGrid extends StatelessWidget {
  const _ConcernsGrid({required this.concerns});

  final List<SkinConcern> concerns;

  @override
  Widget build(BuildContext context) {
    if (concerns.isEmpty) {
      return _Card(
        radius: 22,
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const _IconCircle(icon: Icons.check_rounded, size: 42),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                context.tr('no_concerns_found'),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.historyInk,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final concern in concerns)
              SizedBox(
                width: w,
                child: _ConcernCard(concern: concern),
              ),
          ],
        );
      },
    );
  }
}

class _ConcernCard extends StatelessWidget {
  const _ConcernCard({required this.concern});

  final SkinConcern concern;

  @override
  Widget build(BuildContext context) {
    final key = concernKey(concern.name);
    final asset = concernAsset(key);
    final level = levelOf(concern);

    return _Card(
      radius: 22,
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 12),
      child: SizedBox(
        height: 86,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            asset != null
                ? Image.asset(asset, width: 42, height: 42)
                : const _IconCircle(
                    icon: Icons.face_retouching_natural,
                    size: 42,
                  ),
            const Spacer(),
            Text(
              context.concernName(key),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.historyInk,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              context.tr(level.labelKey),
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.historyMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "سجل التحليلات — تحليل واحد محفوظ"
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.total, required this.onTap});

  final int total;
  final VoidCallback onTap;

  String _subtitle(BuildContext context) {
    if (total == 1) return context.tr('history_saved_1');
    if (total == 2) return context.tr('history_saved_2');
    return context
        .tr('history_saved_n')
        .replaceAll('{n}', context.digits(total));
  }

  @override
  Widget build(BuildContext context) {
    return _Card(
      radius: 20,
      onTap: onTap,
      padding: const EdgeInsetsDirectional.fromSTEB(18, 11, 20, 11),
      child: Row(
        children: [
          const _IconCircle(icon: Icons.history_rounded, size: 42),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('history_page_title'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.historyInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _subtitle(context),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.historyMuted,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 14,
            color: AppColors.historyAccent,
          ),
        ],
      ),
    );
  }
}

/// "التزامك بالروتين — روتينك جاهز" + أيام الأسبوع + صورة المنتجات (ثابتة)
class _RoutineBanner extends StatelessWidget {
  const _RoutineBanner({required this.week, required this.onStart});

  /// آخر 7 أيام (الأقدم الأول)
  final List<bool> week;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final days = [for (var i = 0; i < 7; i++) i < week.length && week[i]];
    final r = BorderRadius.circular(22);

    return Container(
      height: 132,
      decoration: BoxDecoration(
        gradient: AppColors.routineBanner,
        borderRadius: r,
        border: Border.all(color: AppColors.historyCardBorder),
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            const PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Image(
                image: AssetImage('assets/images/routine_products.png'),
                width: 176,
                height: 132,
                fit: BoxFit.contain,
              ),
            ),
            PositionedDirectional(
              start: 20,
              top: 15,
              bottom: 13,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('routine_adherence'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.profileText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('routine_ready'),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.historyInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 0; i < 7; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        Container(
                          width: 15,
                          height: 5,
                          decoration: BoxDecoration(
                            color: days[i]
                                ? AppColors.historyAccent
                                : AppColors.weekDayEmpty,
                            borderRadius: BorderRadius.circular(2.5),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const Spacer(),
                  _GradientPill(
                    label: context.tr('start_today_routine'),
                    width: 140,
                    height: 38,
                    onTap: onStart,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
