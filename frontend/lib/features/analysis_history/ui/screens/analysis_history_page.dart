import 'package:flutter/material.dart';
import 'package:glow_skin/features/analysis_history/logic/history_controller.dart';
import 'package:glow_skin/features/analysis_history/logic/models/progress.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/history_format.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/score_circle.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';
import 'package:provider/provider.dart';

/// Figma: "سجل تحليلات البشرة" (SD-09: opt Analysis History + loop pages)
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

  @override
  Widget build(BuildContext context) {
    final c = context.watch<AnalysisHistoryController>();
    final entries = c.entries;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
            itemCount: entries.length + 2,
            itemBuilder: (context, i) {
              if (i == 0) return _header(context, c.total);
              if (i == entries.length + 1) return _footer(context, c);
              final e = entries[i - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _EntryCard(entry: e, highlighted: i == 1),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, int total) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppLogo(fontSize: 22),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Material(
                color: AppColors.surface,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: context.tr('back'),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios_new, size: 16, color: AppColors.titleDark),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.tr('history_title'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.titleDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (total > 0)
            Text(
              context.tr('history_count').replaceAll('{n}', context.digits(total)),
              style: const TextStyle(fontSize: 13, color: AppColors.hint),
            ),
        ],
      ),
    );
  }

  Widget _footer(BuildContext context, AnalysisHistoryController c) {
    if (c.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator(color: AppColors.brandPurple)),
      );
    }
    if (c.failed) {
      return Center(
        child: TextButton(onPressed: c.loadMore, child: Text(context.tr('try_again'))),
      );
    }
    if (c.entries.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Text(
          context.tr('no_analyses_msg'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.labelPurple),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, this.highlighted = false});

  final AnalysisEntry entry;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final change = entry.changeFromPrevious;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: highlighted ? const Color(0xFFED4880).withValues(alpha: 0.5) : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          _DateTile(date: entry.date),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.isFirst)
                  Text(
                    context.tr('first_scan'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.titleDark,
                    ),
                  )
                else if (change != null)
                  Row(
                    children: [
                      if (change != 0)
                        Icon(
                          change > 0 ? Icons.arrow_drop_up_rounded : Icons.arrow_drop_down_rounded,
                          color: changeColor(change),
                          size: 22,
                        ),
                      Flexible(
                        child: Text(
                          context.changeText(change),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: changeColor(change),
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 4),
                Text(
                  context.visibleConcerns(entry.concernKeys.length),
                  style: const TextStyle(fontSize: 12.5, color: AppColors.hint),
                ),
              ],
            ),
          ),
          ScoreCircle(score: entry.score, label: context.digits(entry.score), size: 54, stroke: 6),
        ],
      ),
    );
  }
}

/// مربع التاريخ (الشهر فوق، اليوم تحت) زي Figma
class _DateTile extends StatelessWidget {
  const _DateTile({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.bgSoftPurple, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 3),
            decoration: const BoxDecoration(
              color: AppColors.bgSoftPurple,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Text(
              context.monthName(date),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: AppColors.brandPurple,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              context.digits(date.day),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.titleDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
