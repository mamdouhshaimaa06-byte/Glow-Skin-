import 'package:flutter/material.dart';
import 'package:glow_skin/features/routine/logic/routine_summary.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';

/// Figma (الرئيسية): كارت "روتين الصباح" / "روتين المساء"
class RoutinePeriodCard extends StatelessWidget {
  const RoutinePeriodCard({
    super.key,
    required this.evening,
    required this.summary,
    this.onTap,
  });

  final bool evening;

  /// null = مفيش روتين لسه
  final PeriodSummary? summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final String subtitle;
    if (s == null) {
      subtitle = context.tr('routine_after_scan');
    } else if (s.finished) {
      subtitle = context.tr('routine_all_done');
    } else if (s.notStarted) {
      subtitle = context
          .tr('steps_not_started')
          .replaceAll('{total}', context.digits(s.total));
    } else {
      subtitle = context
          .tr('steps_of')
          .replaceAll('{done}', context.digits(s.done))
          .replaceAll('{total}', context.digits(s.total));
    }

    return _HomeCard(
      onTap: onTap,
      child: Row(
        children: [
          _GradientIcon(
            icon: evening ? Icons.dark_mode_outlined : Icons.wb_sunny_outlined,
            colors: evening
                ? const [Color(0xFF9F7BFF), Color(0xFF5B3FD6)]
                : const [Color(0xFFFFB86B), Color(0xFFFF6F91)],
            glow: evening ? const Color(0xFF5B3FD6) : const Color(0xFFFF6F91),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr(evening ? 'evening_routine' : 'morning_routine'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E1B3A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF5F5975),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF5F5975)),
        ],
      ),
    );
  }
}

/// Figma (الرئيسية): كارت "سلسلة التزامك"
class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.streak,
    required this.week,
    this.onTap,
  });

  final int streak;

  /// آخر 7 أيام (الأقدم الأول)
  final List<bool> week;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final days = week.length >= 7
        ? week.sublist(week.length - 7)
        : [...List.filled(7 - week.length, false), ...week];
    return _HomeCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _GradientIcon(
                icon: Icons.local_fire_department_rounded,
                colors: [Color(0xFFFF9A5A), Color(0xFFED4880)],
                glow: Color(0xFFF0547A),
                size: 50,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('streak_title'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF5F5975),
                      ),
                    ),
                    Text(
                      context
                          .tr('n_days')
                          .replaceAll('{n}', context.digits(streak)),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E1B3A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          // اليوم الأقدم على اليمين في العربي (نفس اتجاه القراية)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final done in days)
                Container(
                  width: 17,
                  height: 17,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? null : const Color(0xFFF1EEF8),
                    gradient: done
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFFF9A5A), Color(0xFFED4880)],
                          )
                        : null,
                  ),
                  child: done
                      ? const Icon(
                          Icons.check_rounded,
                          size: 11,
                          color: Colors.white,
                        )
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GradientIcon extends StatelessWidget {
  const _GradientIcon({
    required this.icon,
    required this.colors,
    required this.glow,
    this.size = 58,
  });

  final IconData icon;
  final List<Color> colors;
  final Color glow;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
        boxShadow: [
          BoxShadow(
            color: glow.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.45),
    );
  }
}

/// الكارت الأبيض بتاع الرئيسية (Figma: stroke #ECE9F5 + ظل بنفسجي خفيف)
class _HomeCard extends StatelessWidget {
  const _HomeCard({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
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
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: Color(0xFFECE9F5)),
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
