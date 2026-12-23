/// كل أسماء الشاشات في مكان واحد (AppRouter).
/// أي شاشة بتروح لشاشة تانية بالاسم ده بس، من غير ما تعمل import ليها،
/// وده بيمنع إن الـ modules تعتمد على بعض (no cycles - Uses diagram).
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const onboarding2 = '/onboarding2';
  static const onboarding3 = '/onboarding3';
  static const register = '/register';
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const privacyPolicy = '/privacy-policy';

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
