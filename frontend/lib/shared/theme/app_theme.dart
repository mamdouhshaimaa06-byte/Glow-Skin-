import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => forLang('en');

  static ThemeData forLang(String lang) {
    final isArabic = lang == 'ar';

    // الخط الأساسي حسب اللغة، والتاني احتياطي لأي حروف ناقصة
    final String fontFamily = isArabic ? 'Cairo' : 'Inter';
    final List<String> fallback = [isArabic ? 'Inter' : 'Cairo'];

    // 1) قاعدة فيها كل الـ 15 style بالخط الأساسي (مفيش style يرجع لخط النظام)
    //    لون النص الأساسي هنا هو الوحيد، وكل الـ styles بتورّثه
    var base = Typography.material2021(platform: TargetPlatform.android).black
        .apply(
          fontFamily: fontFamily,
          fontFamilyFallback: fallback,
          bodyColor: AppColors.titleDark,
          displayColor: AppColors.titleDark,
        );

    // 2) الـ letterSpacing بيفصل حروف العربي، فبنصفّره في العربي
    if (isArabic) base = _noLetterSpacing(base);

    // 3) الـ specs بتاعت Figma فوق القاعدة (من غير أي لون مكتوب هنا،
    //    إلا الـ labels لأنها رمادية)
    final textTheme = base.copyWith(
      // Splash logo / Header logo (دايماً Inter)
      displayLarge: base.displayLarge?.copyWith(
        fontFamily: 'Inter',
        fontFamilyFallback: const ['Cairo'],
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0,
      ),

      // عنوان كبير (زي "اعرف بشرتك")
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0,
      ),

      // عنوان متوسط (زي "بشرة دهنية")
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0,
      ),

      // نص عادي
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0,
      ),

      // نص صغير
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0,
      ),

      // Labels / Chips / Skip
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0,
        color: AppColors.hint,
      ),

      // Buttons
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.4,
        letterSpacing: 0,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bgBase,
      primaryColor: AppColors.brandPurple,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: AppColors.brandPurple,
            surface: AppColors.bgBase,
          ).copyWith(
            primary: AppColors.brandPurple,
            onSurface: AppColors.titleDark,
            error: AppColors.error,
          ),
      textTheme: textTheme,
      primaryTextTheme: textTheme,

      // الـ spinner والـ cursor بلون الهوية بدل اللون المشتق
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.brandPurple,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.brandPurple,
        selectionColor: AppColors.brandPurple.withValues(alpha: 0.25),
        selectionHandleColor: AppColors.brandPurple,
      ),

      // ── أزرار Material العادية (احتياطي): لو لسه فيه ElevatedButton أو
      // OutlinedButton في أي صفحة، تطلع بألوان الهوية. الزرار الأساسي
      // بالتدرج هو GradientButton من core/widgets (التدرج مش ممكن في ButtonStyle).
      elevatedButtonTheme: ElevatedButtonThemeData(style: _filled(textTheme)),
      filledButtonTheme: FilledButtonThemeData(style: _filled(textTheme)),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brandPurple,
          side: BorderSide(color: AppColors.brandPurple.withValues(alpha: 0.4)),
          minimumSize: const Size(0, 56),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 17),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.brandPurple),
      ),
    );
  }

  static ButtonStyle _filled(TextTheme textTheme) => ButtonStyle(
    backgroundColor: WidgetStateProperty.all(AppColors.btnPurple),
    foregroundColor: WidgetStateProperty.all(Colors.white),
    elevation: WidgetStateProperty.all(0),
    minimumSize: WidgetStateProperty.all(const Size(0, 56)),
    shape: WidgetStateProperty.all(const StadiumBorder()),
    textStyle: WidgetStateProperty.all(
      textTheme.labelLarge?.copyWith(fontSize: 17),
    ),
  );

  static TextTheme _noLetterSpacing(TextTheme t) {
    TextStyle? z(TextStyle? s) => s?.copyWith(letterSpacing: 0);
    return TextTheme(
      displayLarge: z(t.displayLarge),
      displayMedium: z(t.displayMedium),
      displaySmall: z(t.displaySmall),
      headlineLarge: z(t.headlineLarge),
      headlineMedium: z(t.headlineMedium),
      headlineSmall: z(t.headlineSmall),
      titleLarge: z(t.titleLarge),
      titleMedium: z(t.titleMedium),
      titleSmall: z(t.titleSmall),
      bodyLarge: z(t.bodyLarge),
      bodyMedium: z(t.bodyMedium),
      bodySmall: z(t.bodySmall),
      labelLarge: z(t.labelLarge),
      labelMedium: z(t.labelMedium),
      labelSmall: z(t.labelSmall),
    );
  }
}
