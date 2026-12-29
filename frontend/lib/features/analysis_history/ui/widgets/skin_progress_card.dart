import 'package:flutter/material.dart';
import 'package:glow_skin/features/analysis_history/logic/models/progress.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/history_format.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/score_circle.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';

/// Figma (الرئيسية): كارت "تقدم بشرتك" الصغير
class SkinProgressCard extends StatelessWidget {
  const SkinProgressCard({super.key, required this.summary, this.onTap});

  /// null أو فاضي = لسه مفيش تحليل
  final ProgressSummary? summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final latest = summary?.latest;
    final change = summary?.changeFromPrevious;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4B2E83).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: Color(0xFFECE9F5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    latest == null
                        ? Container(
                            width: 50,
                            height: 50,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFF1EAFE),
                            ),
                            child: const Icon(
                              Icons.insights_rounded,
                              color: Color(0xFF8B4CEF),
                            ),
                          )
                        : ScoreCircle(
                            score: latest.score,
                            label: context.digits(latest.score),
                            size: 50,
                            stroke: 5,
                          ),
                    const SizedBox(width: 10),
                    // Figma: العنوان سطر واحد (بيصغر لوحده لو المكان ضيق)
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          context.tr('progress_title'),
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E1B3A),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Container(
                  height: 34,
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (change != null && change != 0) ...[
                        Icon(
                          change > 0
                              ? Icons.trending_up_rounded
                              : Icons.trending_down_rounded,
                          size: 18,
                          color: changeColor(change),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          latest == null
                              ? context.tr('scan_to_start')
                              : change == null
                              ? context.tr('first_scan')
                              : context.changeText(change),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: change == null
                                ? const Color(0xFF047857)
                                : changeColor(change),
                          ),
                        ),
                      ),
                    ],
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
