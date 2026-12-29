import 'package:flutter/material.dart';
import 'package:glow_skin/features/analysis_history/logic/history_controller.dart';
import 'package:glow_skin/features/analysis_history/logic/models/progress.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/history_format.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/score_circle.dart';
import 'package:glow_skin/features/skin_scan/ui/screens/results_page.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:provider/provider.dart';

/// Figma: "صفحة التقدم 9 - سجل التحليلات" (SD-09: opt Analysis History + loop pages)
/// التحليلات متجمعة بالشهر، والأحدث فوق. الضغط على الكارت بيفتح نتيجة التحليل.
class AnalysisHistoryPage extends StatelessWidget {
  const AnalysisHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AnalysisHistoryController(),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // قرّبت من آخر الليستة → الصفحة اللي بعدها (PERF)
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 300) {
        context.read<AnalysisHistoryController>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// عنوان شهر قبل أول تحليل في كل شهر
  List<Object> _rows(List<AnalysisEntry> entries) {
    final rows = <Object>[];
    DateTime? month;
    for (final e in entries) {
      if (month == null ||
          month.year != e.date.year ||
          month.month != e.date.month) {
        month = DateTime(e.date.year, e.date.month);
        rows.add(month);
      }
      rows.add(e);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AnalysisHistoryController>();
    final rows = _rows(c.entries);
    final latest = c.entries.isEmpty ? null : c.entries.first;

    return Scaffold(
      backgroundColor: AppColors.historyBg,
      body: SafeArea(
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 30),
          itemCount: rows.length + 2,
          itemBuilder: (context, i) {
            if (i == 0) return const _Header();
            if (i == rows.length + 1) return _footer(context, c);
            final row = rows[i - 1];
            if (row is DateTime) return _MonthTitle(month: row, first: i == 1);
            final e = row as AnalysisEntry;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _EntryCard(entry: e, highlighted: e.id == latest?.id),
            );
          },
        ),
      ),
    );
  }

  Widget _footer(BuildContext context, AnalysisHistoryController c) {
    if (c.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.historyAccent),
        ),
      );
    }
    if (c.failed) {
      return Center(
        child: TextButton(
          onPressed: c.loadMore,
          child: Text(context.tr('try_again')),
        ),
      );
    }
    if (c.entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Text(
          context.tr('no_analyses_msg'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.historyMuted),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

/// زرار الرجوع (دايرة بيضا 44) + العنوان في النص
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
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
                onTap: () => Navigator.pop(context),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Tooltip(
                    message: context.tr('back'),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: AppColors.historyInk,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 52),
            child: Text(
              context.tr('history_page_title'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.historyInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "ديسمبر ٢٠٢٦"
class _MonthTitle extends StatelessWidget {
  const _MonthTitle({required this.month, required this.first});

  final DateTime month;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: first ? 22 : 12, bottom: 12),
      child: Text(
        '${context.monthName(month)} ${context.digits(month.year)}',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.historyInk,
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, this.highlighted = false});

  final AnalysisEntry entry;

  /// أحدث تحليل: حدود بنفسجي
  final bool highlighted;

  void _open(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultsPage(
          skinType: entry.skinType,
          concerns: entry.concerns.take(3).toList(),
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(22);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: highlighted
              ? AppColors.historyAccent
              : AppColors.historyCardBorder,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: () => _open(context),
        child: SizedBox(
          height: 78,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 18, end: 20),
            child: Row(
              children: [
                _DateTile(day: entry.date.day),
                const SizedBox(width: 18),
                Expanded(child: _EntryTexts(entry: entry)),
                const SizedBox(width: 8),
                ScoreCircle(
                  score: entry.score,
                  label: context.digits(entry.score),
                  size: 46,
                  stroke: 5,
                  fontSize: 14,
                  trackColor: AppColors.scoreTrack,
                  color: AppColors.scoreRing,
                ),
                const SizedBox(width: 20),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.historyAccent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "↑ زادت ٤ نقاط" (أو "أول تحليل") وتحتها "مشكلتان ظاهرتان"
class _EntryTexts extends StatelessWidget {
  const _EntryTexts({required this.entry});

  final AnalysisEntry entry;

  @override
  Widget build(BuildContext context) {
    final change = entry.changeFromPrevious;

    Widget? top;
    if (entry.isFirst) {
      top = Text(
        context.tr('first_analysis'),
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppColors.historyAccent,
        ),
      );
    } else if (change != null) {
      final color = changeColor(change);
      top = Row(
        children: [
          if (change != 0) ...[
            Icon(
              change > 0
                  ? Icons.arrow_upward_rounded
                  : Icons.arrow_downward_rounded,
              size: 15,
              color: color,
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              context.changeText(change),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (top != null) ...[top, const SizedBox(height: 5)],
        Text(
          context.visibleConcerns(entry.concernKeys.length),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 13, color: AppColors.historyMuted),
        ),
      ],
    );
  }
}

/// مربع التاريخ زي نتيجة الحيطة: شريط بنفسجي فوق + حلقتين + رقم اليوم
class _DateTile extends StatelessWidget {
  const _DateTile({required this.day});

  final int day;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 54,
      height: 54,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: AppColors.calendarBorder),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                children: [
                  Container(height: 16, color: AppColors.calendarBand),
                  Expanded(
                    child: Center(
                      child: Text(
                        context.digits(day),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.historyInk,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // الحلقتين اللي طالعين فوق المربع
          for (final x in const [13.0, 37.0])
            Positioned(
              left: x,
              top: -4,
              child: Container(
                width: 4,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.historyAccent,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
