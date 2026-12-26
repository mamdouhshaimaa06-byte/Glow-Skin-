import 'package:flutter/material.dart';
import 'package:glow_skin/shared/widgets/app_background.dart';
import 'package:glow_skin/app/home/home_page.dart';
import 'package:glow_skin/shared/navigation/home_nav_bar.dart';
import 'package:glow_skin/features/analysis_history/ui/screens/progress_page.dart';
import 'package:glow_skin/features/profile/ui/screens/profile_page.dart';
import 'package:glow_skin/features/routine/ui/screens/routine_page.dart';

import 'package:glow_skin/shared/navigation/app_routes.dart';

/// الـ Shell المشترك: الـ bottom nav مرة واحدة + الـ 4 tabs.
///
/// - كل tab بتفضل محفوظة (IndexedStack)، فالرجوع ليها فوري ومن غير request جديد.
/// - كل tab بتتبني أول مرة تتفتح بس (lazy)، فالتطبيق ما بيطلبش الروتين والبروفايل
///   من السيرفر وقت ما يفتح (PERF: Reduce demand).
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    this.initialTab = MainTab.home,
    this.refreshRoutine = false,
  });

  final int initialTab;
  final bool refreshRoutine;

  /// تغيير الـ tab من جوه أي شاشة في الـ shell (بدل ما تعمل push لصفحة جديدة).
  static void goTo(BuildContext context, int tab) =>
      context.findAncestorStateOfType<_MainShellState>()?._onTap(tab);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _tab = widget.initialTab;
  late final Set<int> _opened = {widget.initialTab};

  Widget _buildTab(int i) {
    switch (i) {
      case MainTab.home:
        return const HomePage();
      case MainTab.routine:
        return RoutinePage(regenerate: widget.refreshRoutine);
      case MainTab.progress:
        return const ProgressPage();
      case MainTab.profile:
        return const ProfilePage();
      default:
        return const SizedBox.shrink();
    }
  }

  void _onTap(int i) {
    setState(() {
      _tab = i;
      _opened.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(
          index: _tab,
          children: [
            for (var i = 0; i < 4; i++)
              _opened.contains(i) ? _buildTab(i) : const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
            child: HomeNavBar(currentIndex: _tab, onTap: _onTap),
          ),
        ),
      ),
    );
  }
}
