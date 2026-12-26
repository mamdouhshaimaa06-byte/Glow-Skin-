import 'package:flutter/material.dart';

/// مصدر الألوان الوحيد في الأبلكيشن.
/// القاعدة: أي لون في أي صفحة يتقري من هنا، ومفيش `Color(0x...)` جوه الصفحات.
///
/// الملف مقسم لقسمين:
///  1) الألوان الأساسية (الأسماء اللي تستخدميها من النهاردة).
///  2) أسماء قديمة (@Deprecated) بتشاور على الألوان الأساسية، عشان الكود القديم
///     يفضل شغال، و`flutter analyze` يوريكي كل مكان لسه بيستخدمها.
class AppColors {
  AppColors._();

  // ═══════════════════════════════════════════════
  // 1) الألوان الأساسية
  // ═══════════════════════════════════════════════

  // ── الهوية (اللوجو، اللينكات، الأيقونات المميزة) ──
  static const Color brandPink = Color(0xFFFF5C8A);
  static const Color brandPurple = Color(0xFF8B45F0);

  // ── الأزرار (من Figma): البنفسجي يمين، الوردي شمال ──
  static const Color btnPurple = Color(0xFF9D4BDA);
  static const Color btnPink = Color(0xFFDF4990);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [btnPurple, btnPink],
  );

  // ── خلفية الصفحات (بتستخدمها AppBackground بس) ──
  static const Color bgBase = Color(0xFFF4E6F6);
  static const Color bgGlowPurple = Color(
    0xFFC5A6F7,
  ); // نفس لون التوهج الفعلي في AppBackground
  static const Color bgGlowPink = Color(0xFFF0C0D7);

  // ── أسطح وحقول وأيقونات فاتحة ──
  static const Color surface = Colors.white;
  static const Color bgPurpleSoft = Color(
    0xFFE1C9F4,
  ); // دواير الأيقونات، الـ chips
  static const Color bgPinkSoft = Color(0xFFFAD9E8);
  static const Color fieldFill = Color(0xFFDCCCF6);

  // ── النصوص ──
  static const Color titleDark = Color(0xFF1B1636); // العناوين والنص الأساسي
  static const Color labelPurple = Color(0xFF4A2A7A); // labels وروابط ثانوية
  static const Color hint = Color(0xFF7E7794); // placeholder والنص الخفيف

  // ── خطوط وتفاصيل ──
  static const Color mutedLilac = Color(0xFFC6AACF); // borders وfaded
  static const Color accentMauve = Color(0xFFB966B3);

  // ── حالات ──
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF2E7D32);

  // ── مؤشر قوة الباسورد ──
  static const Color gradGreen = Color(0xFF15771C);
  static const Color gradOrange = Color(0xFFFF8C00);
  static const Color gradPink = Color(0xFFEF0063);
  static const Color gradPurple = Color(0xFF7451B6);

  static const LinearGradient fourColorGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [gradGreen, gradOrange, gradPink, gradPurple],
    stops: [0.0, 0.25, 0.5, 0.75],
  );

  // ═══════════════════════════════════════════════
  // 2) أسماء قديمة، امسحيها واحدة واحدة بعد ما تنقلي الاستخدام
  // ═══════════════════════════════════════════════

  // ألوان الأزرار القديمة
  @Deprecated('Use AppColors.btnPurple')
  static const Color gradientStart = btnPurple;
  @Deprecated('Use AppColors.btnPink')
  static const Color gradientEnd = btnPink;
  @Deprecated('Use AppColors.primaryGradient')
  static const LinearGradient buttonGradient = primaryGradient;
  @Deprecated('Use AppColors.primaryGradient')
  static const LinearGradient brandGradient = primaryGradient;

  // لوجو (نفس ألوان الهوية)
  @Deprecated('Use AppColors.brandPink')
  static const Color logoGlow = brandPink;
  @Deprecated('Use AppColors.brandPurple')
  static const Color logoSkin = brandPurple;

  // خلفيات (كلها دلوقتي من AppBackground)
  @Deprecated('Use AppBackground / AppColors.bgBase')
  static const Color background = bgBase;
  @Deprecated('Use AppBackground / AppColors.bgBase')
  static const Color blush = bgBase;
  @Deprecated('Use AppBackground / AppColors.bgBase')
  static const Color bgLight = bgBase;
  @Deprecated('Use AppBackground / AppColors.bgBase')
  static const Color bgLavender = bgBase;
  @Deprecated('Use AppBackground / AppColors.bgBase')
  static const Color onboardTop = bgBase;
  @Deprecated('Use AppBackground / AppColors.bgBase')
  static const Color onboardBottom = bgBase;
  @Deprecated('Use AppBackground / AppColors.bgBase')
  static const Color onboard2Top = bgBase;
  @Deprecated('Use AppBackground / AppColors.bgBase')
  static const Color onboard2Mid = bgBase;
  @Deprecated('Use AppColors.bgGlowPurple')
  static const Color bgGlow = bgGlowPurple;

  // بنفسجي/وردي فاتح
  @Deprecated('Use AppColors.bgPurpleSoft')
  static const Color primaryPurple = bgPurpleSoft;
  @Deprecated('Use AppColors.bgPurpleSoft')
  static const Color lavender = bgPurpleSoft;
  @Deprecated('Use AppColors.bgPurpleSoft')
  static const Color lilac = bgPurpleSoft;
  @Deprecated('Use AppColors.bgPinkSoft')
  static const Color primaryPink = bgPinkSoft;
  @Deprecated('Use AppColors.bgPinkSoft')
  static const Color pink = bgPinkSoft;
  @Deprecated('Use AppColors.bgPinkSoft')
  static const Color softPink = bgPinkSoft;

  // نصوص غامقة (كانت 4 درجات قريبة من بعض)
  @Deprecated('Use AppColors.titleDark')
  static const Color darkText = titleDark;
  @Deprecated('Use AppColors.titleDark')
  static const Color ink = titleDark;
  @Deprecated('Use AppColors.titleDark')
  static const Color darkButton = titleDark;
  @Deprecated('Use AppColors.titleDark')
  static const Color black = titleDark;

  // أسطح
  @Deprecated('Use AppColors.surface')
  static const Color white = surface;
  @Deprecated('Use AppColors.surface')
  static const Color softWhite = surface;
  @Deprecated('Use AppColors.surface')
  static const Color mist = surface;
  @Deprecated('Use AppColors.hint')
  static const Color grey = hint;

  // موف/بني قديم
  @Deprecated('Use AppColors.accentMauve')
  static const Color accent = accentMauve;
  @Deprecated('Use AppColors.accentMauve')
  static const Color plum = accentMauve;
  @Deprecated('Use AppColors.accentMauve (probably unused, delete)')
  static const Color accentBrown = accentMauve;
  @Deprecated('Use AppColors.accentMauve (probably unused, delete)')
  static const Color rose = accentMauve;

  // تدرج قديم
  @Deprecated('Use AppColors.primaryGradient or a flat bgPurpleSoft')
  static const LinearGradient mainGradient = LinearGradient(
    colors: [bgPurpleSoft, bgPinkSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const Color timelineTrack = Color(0xFFEFE6FA);
  static const Color dividerSoft = Color(0xFFF0EBFA);
  static const Color bgSoftPurple = Color(0xFFEDE7FC);
  static const Color bgSoftPink = Color(0xFFFCE4EF);
  static const Color dotOff = Color(0xFFEFEAF8);
  static const Color labelOff = Color(0xFFB4AEC7);
  static const Color shadowPurple = Color(0x1F8B4CEF);

  // ── ألوان صفحة الـ Onboarding الأولى (ScanPage) ──
  static const Color scanChipBg = Color(0xFFF0EAFB); // خلفية الـ chips
  static const Color scanChipText = Color(0xFF6B3FD6); // لون نص الـ chips
  static const Color scanIconBg = Color(0xFFEEE8FB); // خلفية الدائرة
  static const Color scanIconColor = Color(0xFF7B3FE4); // لون أيقونة القطرة
  static const Color scanSheetBg = Color(0xFFFDF7FD); // خلفية الـ Bottom Sheet
  // ألوان صفحة الـ Login (السوشيال)
  static const Color socialBtnBg1 = Color(0xF2FFFFFF);
  static const Color socialBtnBg2 = Color(0xE6F3ECFA);
  static const Color socialBtnBorder = Color(0xFFE9E0F6);

  // ── ألوان الـ Home ──
  static const Color homeBgTop = Color(0xFFF0E3F8);
  static const Color homeBgPink = Color(0xFFF3DBEE);
  static const Color homeCream = Color(0xFFF9F3FB);
  static const Color homeLilac = Color(0xFFDEC7F2);
  static const Color homeOrchid = Color(0xFFC471C2);
  static const Color homeSlate = Color(0xFF5F5975);
  static const Color homeLilacTop = Color(0xFFE6D3F7);
  static const Color homeLilacBottom = Color(0xFFE4CFF5);
  static const Color homeInk = Color(0xFF2A1B3D);
  static const Color homeGlass = Color(0xB3FFFFFF);
  static const Color homeGlassBorder = Color(0x99FFFFFF);

  // للـ Routine Cards (اللي هنحتاجها في الصفحة)
  static const Color routineMorningIconBg = Color(0xFFFDE3EC);
  static const Color routineMorningIconColor = Color(0xFFED4880);
  static const Color routineEveningIconBg = Color(0xFFEDE4FB);
  static const Color routineEveningIconColor = Color(0xFF8B4CEF);

  // ── ألوان أيقونة الوش (Face Scan Icon) ──
  static const Color faceHair = Color(0xFF9453E6);
  static const Color faceSkin = Color(0xFFFFE3D6);
  static const Color faceBgCircle = Color(0xFFEBDDF8);
  static const Color faceBlush = Color(0x66F06D8F); // شفافية
  static const Color faceScanLineGlow = Color(0x809B59E6); // شفافية
  // ── لون الكارت السفلي في صفحة المنتج ──
  static const Color productSheetBg = Color(0xFFFDF3F9);

  // ── ألوان الـ Scan ──
  static const Color scanRetakeColor = Color(0xFF7C3AED);
  static const Color scanTaglineColor = Color(0xFF6B5F85);
  static const Color scanInk = Color(0xFF1B1530);
  static const Color scanFrameBorder = Color(0xFFF0B6DA);
  static const Color scanPhotoPlaceholderBg = Color(0xFFF3E8F3);
  static const Color scanPhotoPlaceholderIcon = Color(0xFFBBA7E8);
  static const Color scanStepDoneBg = Color(0xFFD9F2E3);
  static const Color scanStepDoneIcon = Color(0xFF2E9E6B);
  static const Color scanStepOffBorder = Color(0xFFD9CCF0);
  static const Color scanProgressTrack = Color(0xFFEFE6FA);
  static const Color scanProgressStart = Color(0xFF9A5CF0);
  static const Color scanProgressEnd = Color(0xFFEE6F92);

  // ── ألوان إضافية للـ Scan ──
  static const Color scanPurple = Color(0xFF9B4FE6); // لون الزرار
  static const Color scanPink = Color(0xFFF06D8F); // لون الزرار
  static const Color scanBarTrack = Color(0xFFEFE9F7); // خلفية شريط الـ Concern
  static const Color scanHighBar = Color(0xFFB794F4); // لون شريط High
  static const Color scanLowBar = Color(0xFF1F7A1F); // لون شريط Low
  // ── ألوان إضافية للـ Scan (النتائج) ──
  static const Color scanRingColor2 = Color(0xFFD257A8);
  static const Color scanRingColor4 = Color(0xFFC25BC0);
  static const Color scanBgSoft = Color(0xFFF3E8F3); // نفس لون placeholder
  static const Color scanOrchid = Color(0xFFC471C2);
}
