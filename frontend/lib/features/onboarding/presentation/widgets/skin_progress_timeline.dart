import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';

/// All the timing of the "Watch your skin glow" animation lives here.
/// Change the numbers to make it faster / slower.
class SkinProgressTimeline {
  SkinProgressTimeline._();

  static const int leadMs = 400; // wait before Week 1 is reached
  static const int stepMs = 1100; // time between two weeks
  static const int holdMs = 2600; // everything stays visible at the end
  static const int totalMs = leadMs + 5 * stepMs + holdMs;

  static const double fadeInMs = 300;
  static const double fadeOutMs = 450;

  /// Sentence k (0..2) appears when this week (0 = Week 1) is reached.
  static const List<int> sentenceWeeks = [0, 1, 2];

  /// Moment (ms) when a week (0..5) is reached.
  static double arrival(int week) => (leadMs + week * stepMs).toDouble();

  /// Position along the weeks: 0.0 (Week 1) .. 5.0 (Week 6).
  /// Each step = short pause on the dot, then a smooth move to the next one.
  static double progress(double e) {
    final x = (e - leadMs) / stepMs;
    if (x <= 0) return 0;
    if (x >= 5) return 5;
    final i = x.floor();
    final f = x - i;
    if (f < .3) return i.toDouble();
    return i + Curves.easeInOut.transform((f - .3) / .7);
  }

  /// Week shown on the label (1..6).
  static int currentWeek(double e) {
    var n = 1;
    for (var i = 0; i < 6; i++) {
      if (e >= arrival(i)) n = i + 1;
    }
    return n;
  }

  /// Fade in at the start of the loop, fade out at the end.
  static double visibility(double e) {
    final fadeIn = (e / fadeInMs).clamp(0.0, 1.0);
    final fadeOut = ((totalMs - e) / fadeOutMs).clamp(0.0, 1.0);
    return math.min(fadeIn, fadeOut);
  }

  /// Small "pop" when a dot is reached.
  static double pop(double e, int week) {
    final since = e - arrival(week);
    if (since < 0 || since > 320) return 1;
    return 1 + .28 * math.sin(math.pi * since / 320);
  }

  /// 0..1 reveal of sentence k.
  static double reveal(double e, int sentence) {
    final since = e - arrival(sentenceWeeks[sentence]);
    return Curves.easeOut.transform((since / 450).clamp(0.0, 1.0));
  }
}

/// Soft colors used by the skin progress widgets
/// (the brand colors come from [AppColors]).
class SkinProgressColors {
  SkinProgressColors._();

  static const track = Color(0xFFEFE6FA);
  static const divider = Color(0xFFF0EBFA);
  static const softPurple = Color(0xFFEDE7FC);
  static const softPink = Color(0xFFFCE4EF);
  static const dotOff = Color(0xFFEFEAF8);
  static const labelOff = Color(0xFFB4AEC7);

  static const purple = AppColors.brandPurple;
  static const pink = AppColors.logoGlow;
  static const dark = AppColors.titleDark;
}
