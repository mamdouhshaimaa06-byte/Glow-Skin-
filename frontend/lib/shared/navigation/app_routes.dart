import 'package:flutter/material.dart';

/// كل أسماء الشاشات في مكان واحد (AppRouter).
/// أي شاشة بتروح لشاشة تانية بالاسم ده بس، من غير ما تعمل import ليها،
/// وده بيمنع إن الـ modules تعتمد على بعض (no cycles - Uses diagram).
class AppRoutes {
  AppRoutes._();

  /// بيخلّي أي حتة في التطبيق (زي ApiClient لما يجي 401) تقدر تغيّر الشاشة
  static final navigatorKey = GlobalKey<NavigatorState>();
  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const onboarding2 = '/onboarding2';
  static const onboarding3 = '/onboarding3';
  static const register = '/register';
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const privacyPolicy = '/privacy-policy';
  static const favorites = '/favorites';
  static const language = '/language';

  /// الـ shell اللي فيه الـ 4 tabs. ممكن تبعتي رقم الـ tab في arguments:
  /// Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (r) => false,
  ///     arguments: MainTab.routine);
  static const home = '/home';
}

/// ترتيب الـ tabs في الـ bottom nav (نفس ترتيب HomeNavBar).
class MainTab {
  MainTab._();

  static const home = 0;
  static const routine = 1;
  static const progress = 2;
  static const profile = 3;
}

/// الـ arguments اللي ممكن تتبعت مع AppRoutes.home
class ShellArgs {
  const ShellArgs({this.tab = MainTab.home, this.refreshRoutine = false});

  final int tab;

  /// true بعد تحليل جديد: الروتين يتبني من جديد من آخر تحليل
  final bool refreshRoutine;
}
