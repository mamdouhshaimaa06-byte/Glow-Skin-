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
  static const Color bgBase = Color(0xFFF8F7FC);
  static const Color splashBg = Color(0xFFF4E6F6);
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
  // ── حقول الإدخال والاختيارات (Figma: إنشاء حساب) ──
  static const Color fieldBorder = Color(0xFFECE9F5); // حدود الحقل العادي
  static const Color fieldIcon = Color(0xFF9A8FBF); // أيقونات الحقول
  static const Color fieldText = Color(0xFF3A3350); // النص اللي المستخدم بيكتبه
  static const Color chipSelectedBg = Color(
    0xFFF1E9FE,
  ); // خلفية الاختيار المتحدد
  static const Color accentViolet = Color(
    0xFF7C3AED,
  ); // الروابط والاختيار المتحدد
  static const Color subtitleGrey = Color(
    0xFF55516D,
  ); // العناوين الفرعية والنص الثانوي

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
  // شاشة التحليل (Figma: 06 تحليل البشرة)
  static const Color scanStepDone = Color(
    0xFF10B981,
  ); // حلقة وعلامة الفحص اللي خلص
  static const Color scanStepPending = Color(0xFFE9E4F3); // حلقة الفحص اللي لسه
  static const Color scanProgressTrack = Color(
    0xFFEDE5FB,
  ); // خلفية حلقة الفحص الحالي
  static const Color scanProgressStart = Color(
    0xFF8B4CEF,
  ); // الحلقة بتبدأ بنفسجي
  static const Color scanProgressEnd = Color(0xFFED4880); // وتخلص وردي
  static const Color scanNowTitle = Color(0xFFC2185B); // "نفحص الآن"

  // صفحة المنتج (Figma: صفحة المنتج 1 و 2)
  static const Color sheetHandle = Color(0xFFD9D1EA); // المقبض اللي فوق الشيت
  static const Color favoriteRed = Color(0xFFE5253F); // القلب
  static const Color productPrice = Color(0xFF6D3BD1); // السعر و"عرض الكل"
  static const Color ingredientIconBg = Color(
    0xFFF1EAFE,
  ); // صندوق أيقونة المكوّن
  static const Color productDivider = Color(0xFFECE7F5); // الخط بين المكونات
  static const Color similarCardBg = Color(
    0xFFECE6F8,
  ); // صندوق صورة المنتج المشابه
  static const Color warnRowBg = Color(
    0xFFFFF4CC,
  ); // صف المكوّن اللي عليه تحذير
  static const Color warnIcon = Color(0xFFF2B200);
  static const Color warnText = Color(0xFF7A5200); // "يُستخدم بحذر"
  static const Color warnDesc = Color(
    0xFF6B5A2A,
  ); // وصف المكوّن اللي عليه تحذير

  // مستوى المشكلة في صفحة النتيجة (Figma: 07 نتيجة بشرتك)

  static const Color sevHigh = Color(0xFFE11D48); // شرط وعلامات "مرتفعة"
  static const Color sevHighText = Color(0xFFBE123C);
  static const Color sevMedium = Color(0xFFF59E0B); // "متوسطة"
  static const Color sevMediumText = Color(0xFFB45309);
  static const Color sevLow = Color(0xFF10B981); // "بسيطة"
  static const Color sevLowText = Color(0xFF047857);

  // سجل التحليلات (Figma: صفحة التقدم 9 - سجل التحليلات)
  static const Color historyBg = Color(0xFFF8F9FA); // خلفية الصفحة
  static const Color historyInk = Color(0xFF1F2937); // العنوان والأرقام
  static const Color historyMuted = Color(0xFF6B7280); // "مشكلتان ظاهرتان"
  static const Color historyCardBorder = Color(
    0xFFE5E7EB,
  ); // حدود الكارت العادي
  static const Color historyAccent = Color(
    0xFF8C5CD6,
  ); // الكارت الأحدث والسهم و"أول تحليل"
  static const Color calendarBorder = Color(0xFFDDD3F5); // حدود مربع التاريخ
  static const Color calendarBand = Color(
    0xFFE4D9FA,
  ); // الشريط اللي فوق مربع التاريخ
  static const Color scoreTrack = Color(0xFFEDE7FA); // خلفية دايرة الدرجة
  static const Color scoreRing = Color(
    0xFFED4880,
  ); // الجزء المليان من دايرة الدرجة
  static const Color changeUp = Color(0xFF047857); // "زادت"
  static const Color changeDown = Color(0xFFC62828); // "قلّت"

  // صفحة حسابي (Figma: حسابي)
  static const Color profileBg = Color(0xFFF8F9FA); // خلفية الصفحة
  static const Color profileInk = Color(0xFF1F2937); // العناوين والأرقام
  static const Color profileText = Color(0xFF4B5563); // النص الثانوي
  static const Color profileMuted = Color(0xFF6B7280); // الإيميل والسهم
  static const Color profileCardBorder = Color(0xFFE5E7EB); // حدود الكروت
  static const Color profileAccent = Color(
    0xFF8C5CD6,
  ); // أيقونة الصورة وزرار تعديل والـ switch
  static const Color profileAvatarBg = Color(0xFFF3E8FF); // دايرة الصورة
  static const Color editChipBorder = Color(0xFFD9C8F5); // حدود زرار تعديل
  static const Color premiumBg = Color(0xFFF7F3FE); // كارت Glowy Premium
  static const Color premiumBorder = Color(0xFFE3D8F8);
  static const Color menuDivider = Color(0xFFEEF0F3); // الخط بين صفوف القايمة
  static const Color logoutText = Color(0xFFC2264B); // "تسجيل الخروج"
  static const Color cardShadow = Color(0x0D1F2937); // ظل خفيف تحت الكروت
  // صفحة تقدم بشرتك (Figma: صفحة التقدم 6 و 7)
  static const Color progressIconBg = Color(
    0xFFF3EFFD,
  ); // دواير الأيقونات وفقاعة "بداية رحلتك"
  static const Color progressDashed = Color(
    0xFFC9B5F5,
  ); // الدايرة المتقطعة والرسم الفاضي
  static const Color chartGrid = Color(0xFFECE9F2); // خطوط الرسم
  static const Color chartAxis = Color(0xFFE2DAF3); // خط الصفر في الرسم
  static const Color weekDayEmpty = Color(
    0xFFDCD0F5,
  ); // يوم الروتين اللي لسه ما خلصش
  static const LinearGradient routineBanner = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFF7F3FE), Color(0xFFF1EAFC)],
  );
  // قوة كلمة المرور (Figma: new-password - قوية)
  static const Color strengthTrack = Color(0xFFE6DDF6); // الخط الفاضي
  static const Color strengthWeak = Color(0xFFDC2626); // "ضعيفة"
  static const Color strengthFair = Color(0xFFD97706); // "متوسطة"
  static const Color strengthGood = Color(0xFF65A30D); // "جيدة"
  static const Color strengthStrong = Color(0xFF15803D); // "قوية"
  /// أحمر في أول الخط (يمين في العربي) ← برتقالي ← أخضر في آخره
  static const LinearGradient strengthGradient = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [Color(0xFFDC2626), Color(0xFFF59E0B), Color(0xFF16A34A)],
  );
  // مربعات الأيقونات الملونة (من فوق شمال لتحت يمين)
  static const LinearGradient tilePurple = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFA57BEA), Color(0xFF7440CF)],
  );
  static const LinearGradient tilePink = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF7FA8), Color(0xFFE93D7C)],
  );
  static const LinearGradient tileOrange = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFB660), Color(0xFFFF8250)],
  );
  static const LinearGradient tileGreen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3ED3A2), Color(0xFF14A277)],
  );
  static const LinearGradient tileRed = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8D82), Color(0xFFE4484E)],
  );

  /// زرار "اشترك": بنفسجي من اليمين لوردي في الشمال
  static const LinearGradient subscribeGradient = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [Color(0xFF8B4CEF), Color(0xFFED4880)],
  ); // ── ألوان إضافية للـ Scan ──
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

  // صفحة الروتين (Figma: 09 الروتين)
  static const Color toggleBg = Color(0xFFEEEAF6); // خلفية زرار الصباح/المساء
  static const Color routineDone = Color(
    0xFF8D5DD7,
  ); // دايرة وشرطة الخطوة اللي خلصت
  static const Color routineTodo = Color(
    0xFFC9B6F0,
  ); // دايرة وشرطة الخطوة اللي لسه
  static const Color productBoxBorder = Color(
    0xFFE9E0F8,
  ); // حدود صندوق صورة المنتج
}
