import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/shared/localization/locale_provider.dart';

class AppStrings {
  AppStrings._();

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // Brand
      'app_name': 'Glowy Skin',
      'logo_1': 'Glowy ',
      'logo_2': 'Skin',

      // Common
      'skip': 'Skip',
      'next': 'Next',

      // Auth
      'welcome_back': 'Welcome back',
      'login': 'Log in',
      'register': 'Create account',
      'email': 'Email Address',
      'password': 'Password',
      'forgot_password': 'Forgot password?',
      'new_here': 'New here?',
      'already_have_account': 'Already have an account?',

      // Home
      'greet_morning': 'Good morning,',
      'greet_afternoon': 'Good afternoon,',
      'greet_evening': 'Good evening,',
      'hi_name': 'Hi, {name}',
      'todays_routine': "Today's Routine",
      'open': 'Open',
      'routine_morning': 'Morning',
      'routine_evening': 'Evening',
      'last_analysis': 'Your last analysis',
      'view_all': 'View all',
      'progress_soon': 'Progress Tracker coming soon!',
      'cancel': 'Cancel',
      'open_settings': 'Open Settings',
      'not_now': 'Not Now',
      'allow': 'Allow',
      'cam_needed_title': 'Camera Permission Needed',
      'cam_needed_body':
          'We need camera access to analyze your skin. Please enable it in settings.',
      'cam_access_title': 'Camera Access',
      'cam_access_body':
          'Glowy Skin needs camera access to analyze your skin. Your photos are processed securely and are not shared.',
      'cam_required_snack': 'Camera permission is required to take a photo.',
      'cam_open_fail':
          "Couldn't open the camera. Allow camera access in Settings.",
      'gallery_open_fail':
          "Couldn't open your photos. Allow photo access in Settings.",

      // Profile
      'profile': 'Profile',
      'settings': 'Settings',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'notifications': 'Notifications',
      'logout': 'Log out',

      // Navigation
      'home': 'Home',
      'routine': 'Routine',
      'products': 'Products',

      // Routine
      'your_routine': 'Your Routine',
      'morning': 'Morning',
      'evening': 'Evening',
      'your_skin_routine_title': 'Your Skin Routine',
      'steps_done_today': '{done} of {total} steps done today',
      'routine_saved_toast': 'Routine saved ✅',
      'save_my_routine_btn': 'Save my routine',
      'view_product': 'View product',

      // Splash
      'know_your_skin': 'Know your skin',

      // Onboarding 1
      'scan_your_skin': 'Scan your skin',
      'oily_skin_lower': 'Oily skin',
      'concerns': 'Concerns',
      'acne': 'Acne',
      'dark_spots': 'Dark spots',
      'blackheads': 'Blackheads',
      'wrinkles': 'Wrinkles',
      'step_cleanser': 'Cleanser',
      'hello_name': 'Hi, {name}',
      'morning_routine': 'Morning routine',
      'evening_routine': 'Evening routine',
      'steps_of': '{done} of {total} steps',
      'steps_not_started': '{total} steps, not started yet',
      'routine_all_done': 'All steps done today',
      'routine_after_scan': 'Scan your skin to get it',
      'streak_title': 'Your streak',
      'n_days': '{n} days',
      'scan_to_start': 'Scan to start',
      'my_account': 'My account',
      'skin_type_label': 'Skin type',
      'last_score': 'Last score',
      'streak_days': 'Day streak',
      'favorites': 'Favorites',
      'n_products': '{n} products',
      'privacy_terms': 'Privacy & terms',
      'choose_language': 'Choose language',
      'edit_profile': 'Edit profile',
      'name_label': 'Name',
      'name_required': 'Please enter your name',
      'skin_goals': 'Your skin goals',
      'current_products': 'Products you use now',
      'current_products_hint': 'Separate them with commas',
      'save': 'Save',
      'change_password': 'Change password',
      'current_password': 'Current password',
      'password_changed': 'Password changed',
      'delete_account': 'Delete account',
      'delete_account_msg': 'This deletes your account, photos, analyses, routine and favorites. It cannot be undone.',
      'delete_confirm_password': 'Enter your password to confirm',
      'delete': 'Delete',
      'account_deleted': 'Your account was deleted',
      'wrong_password': 'Password is incorrect',
      'favorites_empty': 'No favorite products yet. Tap the heart on any product.',
      'skin_short_oily': 'Oily',
      'skin_short_dry': 'Dry',
      'skin_short_normal': 'Normal',
      'skin_short_combination': 'Combination',
      'progress_title': 'Your skin progress',
      'your_skin_score': 'Your skin score',
      'scanned_on': 'Scanned {date}',
      'out_of_100': 'of 100',
      'points_up': 'Up {n} points',
      'points_down': 'Down {n} points',
      'points_same': 'No change',
      'n_points': '{n} pts',
      'first_scan': 'First scan',
      'score_trend': 'Your score over time',
      'concern_improved': '{name} improved',
      'history_title': 'Skin analysis history',
      'history_count': '{n} analyses',
      'history_summary': '{n} analyses, latest {date}',
      'concerns_visible_0': 'No visible concerns',
      'concerns_visible_1': '1 visible concern',
      'concerns_visible_2': '2 visible concerns',
      'concerns_visible_n': '{n} visible concerns',
      'no_analyses_title': 'No analyses yet',
      'no_analyses_msg': 'Scan your skin to see your progress here.',
      'chart_need_two': 'You need at least two scans to see the trend.',
      'month_1': 'January',
      'month_2': 'February',
      'month_3': 'March',
      'month_4': 'April',
      'month_5': 'May',
      'month_6': 'June',
      'month_7': 'July',
      'month_8': 'August',
      'month_9': 'September',
      'month_10': 'October',
      'month_11': 'November',
      'month_12': 'December',
      'routine_needs_scan_title': 'No routine yet',
      'routine_needs_scan_msg': 'Scan your skin first, and we will build your routine from the result.',
      'routine_needs_scan_btn': 'Scan my skin',
      'try_again': 'Try again',
      'err_no_face_title': 'No face found',
      'err_no_face_msg': 'Please take a clear photo of your face.',
      'err_multiple_faces_title': 'More than one face',
      'err_multiple_faces_msg': 'Please take a photo of one face only.',
      'err_blurry_title': 'Photo is blurry',
      'err_blurry_msg': 'Hold the phone still and try again.',
      'err_too_dark_title': 'Photo is too dark',
      'err_too_dark_msg': 'Move to better light and try again.',
      'err_too_bright_title': 'Photo is too bright',
      'err_too_bright_msg': 'Avoid direct light and try again.',
      'err_face_too_small_title': 'Face is too small',
      'err_face_too_small_msg': 'Move closer to the camera.',
      'err_low_resolution_title': 'Low quality photo',
      'err_low_resolution_msg': 'Please use a higher quality photo.',
      'err_ai_failed_title': 'Analysis failed',
      'err_ai_failed_msg': 'Something went wrong while analyzing, please try again.',
      'err_model_quota_exceeded_title': 'Analysis is busy',
      'err_model_quota_exceeded_msg': 'Too many analyses right now, please try later.',
      'err_network_title': 'No connection',
      'err_network_msg': 'We cannot reach the server. Check your internet and try again.',
      'err_timeout_title': 'Taking too long',
      'err_timeout_msg': 'The server took too long to answer, please try again.',
      'err_server_title': 'Server problem',
      'err_server_msg': 'Something went wrong on our side, please try again.',
      'err_unknown_title': 'Photo not suitable',
      'err_unknown_msg': 'Please try another photo.',
      'step_treatment': 'Treatment',
      'step_moisturizer': 'Moisturizer',
      'step_protect': 'Sun protection',
      'usage_warning': 'Usage warning',
      'favorite_failed': 'Could not update favorites, try again',
      'pores': 'Enlarged pores',

      // Onboarding 2
      'onb2_title': 'Your skin\nYour routine',
      'onb2_desc_before': '',
      'onb2_desc_after':
          ' turns your skin analysis into\na personalized morning and evening routine.\nSimple steps, matched to your skin needs.',

      // Results
      'your_result': 'Your result',
      'your_skin_type': 'Your Skin Type',
      'oily_skin': 'Oily Skin',
      'dry_skin': 'Dry Skin',
      'normal_skin': 'Normal Skin',
      'combination_skin': 'Combination Skin',
      'sensitive_skin': 'Sensitive Skin',
      'detected_concerns': 'Detected concerns',
      'concerns_found': '{n} found',
      'high': 'High',
      'medium': 'Medium',
      'low': 'Low',
      'view_routine': 'View Routine',
      'retake_scan': 'Retake scan',
      'disclaimer': 'Cosmetic insights, not a medical diagnosis.',
      'no_concerns_found': 'No clear concerns found',
      'analyzing_title': 'Your Skin Analysis',
      // Onboarding 3
      'onb3_title': 'Your skin glows\nweek after week',
      'skin_progress': 'Your skin progress',
      'rough_skin': 'Rough skin',
      'getting_better': 'Getting better →',
      'glowing_skin': 'Glowing skin',
      'weekly_checkins': 'Your weekly check-ins',
      'whats_getting_better': 'What is getting better?',
      'fewer_blackheads': 'Fewer blackheads',
      'fewer_breakouts': 'Fewer breakouts',
      'lighter_dark_spots': 'Lighter dark spots',
      'week_n': 'Week {n}',
      'get_started': 'Get Started',

      // Shelf
      'shelf_cleanse': '01 · CLEANSE',
      'shelf_treat': '02 · TREAT',
      'shelf_restore': '03 · RESTORE',

      // Scan card
      'btn_take_photo': 'Take Photo',
      'btn_upload': 'Upload',

      // Tips
      'tips_title': 'Tips for a better scan',
      'tip_light': 'Natural light',
      'tip_light_sub': 'Face a window',
      'tip_nomakeup': 'No makeup',
      'tip_nomakeup_sub': 'Bare skin',
      'tip_face': 'Face forward',
      'tip_face_sub': 'Look straight',
      'photos_private': 'Your photos stay private',

      // Routine mini card
      'steps_progress': '{done}/{total} done',

      // Nav bar
      'nav_progress': 'Progress',
      'nav_profile': 'Profile',

      // Login
      'login_title': 'Welcome\nback',
      'login_sub': 'A little care, every day.',
      'enter_email': 'Enter your email',
      'enter_password': 'Enter your password',
      'valid_email': 'Enter a valid email',
      'password_required': 'Enter your password',
      'or_continue': 'or continue with',
      'continue_google': 'Continue with Google',
      'private_tagline': 'Private. Personal. Always yours.',
      'create_an_account': 'Create an account',
      'welcome_toast': 'Welcome! ✅',
      'welcome_back_toast': 'Welcome back! ✅',
      'login_failed': 'Login failed',
      'google_failed': 'Google Sign-In failed',
      'google_token_failed': 'Failed to get Google token',
      'google_error': 'Google Sign-In error',

      // Register
      'create_your_account': 'Create your account',
      'start_routine_sub': 'Start your healthy skin routine',
      'full_name': 'Full Name',
      'enter_name': 'Enter your name',
      'confirm_password': 'Confirm Password',
      'confirm_password_hint': 'Confirm your password',
      'at_least_8': 'At least 8 characters',
      'passwords_dont_match': 'Passwords do not match',
      'agree_terms': 'By creating an account, you agree to our ',
      'terms_privacy': 'Terms & Privacy Policy',
      'agree_required': 'Please agree to the Terms & Privacy Policy',
      'something_wrong': 'Something went wrong',

      // Product Details
      'product_details': 'Product Details',
      'key_ingredients': 'Key ingredients',
      'view_all_ingredients': 'View all ingredients >',
      'buy_now': 'Buy Now',
      'similar_products': 'Similar products',
      'add_to_favorites': 'Add to favorites',
      'remove_from_favorites': 'Remove from favorites',
      'back': 'Back',

      // Forgot Password
      'forgot_your_password': 'Forgot your password?',
      'forgot_subtitle':
          "No worries. Enter your email and we'll\nsend you a 6-digit code to reset it.",
      'email_hint_example': 'sarah@example.com',
      'enter_email_required': 'Please enter your email',
      'send_code': 'Send code',
      'back_to_login': 'Back to log in',
      'data_safe': 'Your data is safe with us',
      'failed_send_code': 'Failed to send code',

      // Verify Code
      'check_your_email': 'Check your email',
      'we_sent_code_to': 'We sent a 6-digit code to\n',
      'resend_code_in': 'Resend code in ',
      'resend_code': 'Resend code',
      'sending': 'Sending...',
      'new_code_sent': 'New code sent! ✅',
      'failed_to_resend': 'Failed to resend',
      'code_expired': 'Code expired. Please request a new one.',
      'account_created': 'Account created successfully! ✅',
      'verification_failed': 'Verification failed',
      'verify': 'Verify',
      'wrong_email': 'Wrong email? ',
      'change_it': 'Change it',

      // Reset Password
      'create_new_password': 'Create new password',
      'reset_password_subtitle':
          'Make it strong and different from\nyour previous password.',
      'new_password': 'New Password',
      'please_enter_password': 'Please enter a password',
      'use_at_least_8': 'Use at least 8 characters',
      'please_confirm_password': 'Please confirm your password',
      'reset_password': 'Reset password',
      'password_reset_success': 'Password reset successful! ✅',
      'failed_reset_password': 'Failed to reset password',
      'strength_weak': 'Weak',
      'strength_fair': 'Fair',
      'strength_good': 'Good',
      'strength_strong': 'Strong',

      'lets_understand': "Let's understand your skin",

      'password_updated': 'Password updated',
      'password_updated_desc':
          'Your password has been changed.\nYou can now log in with it.',

      'product_name_placeholder': '[Product name]',
      'price_placeholder': '\$—',
      'an_step_done': 'Detecting skin type',
      'an_step_blackheads': 'Detecting blackheads...',
      'an_step_darkspots': 'Checking dark spots...',
      'ai_progress': 'AI analysis in progress',
      'photo_private': 'Your photo stays private',

      'analysis_failed': 'Analysis failed. Please try again.',
      'unknown_skin': 'Unknown',

      // Questionnaire steps 2-4
      'allergy_title': 'Any ingredient allergies?',
      'allergy_none': 'No allergies that I know of',
      'allergy_alcohol': 'Alcohol',
      'allergy_vitamin_c': 'Vitamin C',
      'allergy_aha': 'AHA acids',
      'allergy_sulfates': 'Sulfates',
      'allergy_parabens': 'Parabens',
      'allergy_essential_oils': 'Essential oils',
      'allergy_other_hint': 'Other: ingredient name',
      'allergy_disclaimer':
          'Exclusion relies on the ingredients we have on record. Check the ingredient list on the package and patch test the product before use.',
      'products_title': 'What are you using now?',
      'products_subtitle': 'You can pick more than one product.',
      'product_cleanser': 'Face wash',
      'product_cleanser_sub': 'Cleansing',
      'product_serum': 'Serum',
      'product_serum_sub': 'Treatment',
      'product_moisturizer': 'Moisturizer',
      'product_moisturizer_sub': 'Hydration',
      'product_sunscreen': 'Sunscreen',
      'product_sunscreen_sub': 'Protection',
      'product_none': "I don't use any products",
      'summary_title': 'Ready to build your routine',
      'summary_subtitle':
          'You can edit your answers anytime from your account.',
      'summary_goal': 'Goal',
      'summary_allergies': 'Allergies',
      'summary_products': 'Current products',
      'summary_edit': 'Edit',
      'summary_build': 'Build my routine',
      'list_separator': ', ',

      // Skin Goal
      'goal_title': 'What is your skincare goal?',
      'goal_subtitle':
          "We'll build your routine around this goal. You can change it anytime.",
      'goal_acne': 'Acne and breakouts',
      'goal_acne_sub': 'Reduce pimples and their marks',
      'goal_even_tone': 'Even skin tone',
      'goal_even_tone_sub': 'Fade dark spots',
      'goal_wrinkles': 'Wrinkles and fine lines',
      'goal_wrinkles_sub': 'A more youthful look',
      'goal_shine': 'Shine control',
      'goal_shine_sub': 'Balanced skin and cleaner pores',
      'goal_hydration': 'Hydration',
      'goal_hydration_sub': 'Softness and comfort all day',

      // Questions Flow
      'q_age_title': 'How old are you?',
      'q_age_subtitle':
          'Skin changes with age, so this helps us tune your analysis.',
      'q_age_18_24': '18–24',
      'q_age_25_34': '25–34',
      'q_age_35_44': '35–44',
      'q_age_45_plus': '45+',

      'q_concerns_title': 'What bothers your skin most?',
      'q_concerns_subtitle': 'Pick up to 3 and the AI will focus on them.',
      'q_concern_acne': 'Acne',
      'q_concern_wrinkles': 'Wrinkles',
      'q_concern_dark_spots': 'Dark spots',
      'q_concern_dryness': 'Dryness',
      'q_concern_oiliness': 'Oiliness',
      'q_concern_sensitivity': 'Sensitivity',

      'q_allergies_title': 'Any ingredient allergies?',
      'q_allergies_subtitle': 'We will keep them out of your recommendations.',
      'q_allergy_retinol': 'Retinol',
      'q_allergy_fragrance': 'Fragrance',
      'q_allergy_salicylic': 'Salicylic Acid',
      'q_allergy_none': 'None',

      'q_step_of': 'Step {current} of {total}',
      'q_next': 'Next',
      'q_finish': 'Finish',
      'q_back': 'Back',
    },

    'ar': {
      'analysis_failed': 'فشل التحليل. حاول مرة أخرى.',
      'unknown_skin': 'غير معروف',

      'product_name_placeholder': 'اسم المنتج',
      'price_placeholder': '—جنيه',

      // Brand
      'app_name': 'Glowy Skin',
      'logo_1': 'Glowy ', // 👈 سيبي المسافة بعد الحرف
      'logo_2': 'Skin',

      // Common
      'skip': 'تخطي',
      'next': 'التالي',

      'password_updated': 'تم تحديث كلمة المرور',
      'password_updated_desc':
          'تم تغيير كلمة المرور.\nيمكنك الآن تسجيل الدخول بها.',

      // Auth
      'welcome_back': 'اهلاً بعودتك',
      'login': 'تسجيل الدخول',
      'register': 'إنشاء حساب',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'forgot_password': 'نسيت كلمة المرور؟',
      'new_here': 'جديد هنا؟',
      'already_have_account': 'لديك حساب بالفعل؟',

      'lets_understand': 'خلينا نفهم بشرتك',
      // Home
      'greet_morning': 'صباح الخير،',
      'greet_afternoon': 'نهارك سعيد،',
      'greet_evening': 'مساء الخير،',
      'hi_name': 'أهلاً، {name}',
      'todays_routine': 'روتينك',
      'open': 'فتح',
      'routine_morning': 'الصباح',
      'routine_evening': 'المساء',
      'last_analysis': 'آخر تحليل',
      'view_all': 'عرض الكل',
      'progress_soon': 'تتبّع التقدّم قريباً!',
      'cancel': 'إلغاء',
      'open_settings': 'فتح الإعدادات',
      'not_now': 'ليس الآن',
      'allow': 'سماح',
      'cam_needed_title': 'مطلوب إذن الكاميرا',
      'cam_needed_body':
          'نحتاج الوصول للكاميرا لتحليل بشرتك. من فضلك فعّله من الإعدادات.',
      'cam_access_title': 'الوصول للكاميرا',
      'cam_access_body':
          'جلوي سكن يحتاج الوصول للكاميرا لتحليل بشرتك. صورك تُعالج بأمان ولا تتم مشاركتها.',
      'cam_required_snack': 'إذن الكاميرا مطلوب لالتقاط صورة.',
      'cam_open_fail':
          'تعذّر فتح الكاميرا. اسمح بالوصول للكاميرا من الإعدادات.',
      'gallery_open_fail': 'تعذّر فتح الصور. اسمح بالوصول للصور من الإعدادات.',

      // Profile
      'profile': 'الملف الشخصي',
      'settings': 'الإعدادات',
      'dark_mode': 'الوضع الداكن',
      'language': 'اللغة',
      'notifications': 'الإشعارات',
      'logout': 'تسجيل الخروج',

      // Navigation
      'home': 'الرئيسية',
      'routine': 'الروتين',
      'products': 'المنتجات',

      // Routine
      'your_routine': 'روتينك',
      'morning': 'الصباح', // 👈 اتعدّل
      'evening': 'المساء', // 👈 اتعدّل
      'your_skin_routine_title': 'روتين بشرتك',
      'steps_done_today': '{done} من {total} خطوات اليوم', // 👈 اتعدّل
      'routine_saved_toast': 'تم حفظ الروتين ✅',
      'save_my_routine_btn': 'حفظ روتيني',
      'view_product': 'عرض المنتج',

      // Splash
      'know_your_skin': 'اعرف بشرتك',

      // Onboarding 1
      'scan_your_skin': 'اعرف بشرتك',
      'oily_skin_lower': 'بشرة دهنية',
      'concerns': 'المشاكل',
      'acne': 'حب الشباب',
      'dark_spots': 'البقع الداكنة',
      'blackheads': 'الرؤوس السوداء',
      'wrinkles': 'التجاعيد',
      'step_cleanser': 'غسول',
      'hello_name': 'أهلاً، {name}',
      'morning_routine': 'روتين الصباح',
      'evening_routine': 'روتين المساء',
      'steps_of': '{done} من {total} خطوات',
      'steps_not_started': '{total} خطوات، لم يبدأ بعد',
      'routine_all_done': 'خلّصتي كل الخطوات النهارده',
      'routine_after_scan': 'اعملي تحليل عشان يظهر',
      'streak_title': 'سلسلة التزامك',
      'n_days': '{n} يومًا',
      'scan_to_start': 'ابدئي بتحليل',
      'my_account': 'حسابي',
      'skin_type_label': 'نوع البشرة',
      'last_score': 'آخر نتيجة',
      'streak_days': 'يوم التزام',
      'favorites': 'المفضلة',
      'n_products': '{n} منتجات',
      'privacy_terms': 'الخصوصية والشروط',
      'choose_language': 'اختاري اللغة',
      'edit_profile': 'تعديل البروفايل',
      'name_label': 'الاسم',
      'name_required': 'من فضلك اكتبي اسمك',
      'skin_goals': 'أهدافك لبشرتك',
      'current_products': 'المنتجات اللي بتستخدميها دلوقتي',
      'current_products_hint': 'افصلي بينهم بفاصلة',
      'save': 'حفظ',
      'change_password': 'تغيير الباسورد',
      'current_password': 'الباسورد الحالي',
      'password_changed': 'الباسورد اتغير',
      'delete_account': 'حذف الحساب',
      'delete_account_msg': 'ده هيمسح حسابك وصورك وتحاليلك والروتين والمفضلة، ومش هينفع ترجعيهم.',
      'delete_confirm_password': 'اكتبي الباسورد عشان نتأكد إنه انتي',
      'delete': 'حذف',
      'account_deleted': 'حسابك اتمسح',
      'wrong_password': 'الباسورد غلط',
      'favorites_empty': 'لسه مفيش منتجات في المفضلة. دوسي على القلب في أي منتج.',
      'skin_short_oily': 'دهنية',
      'skin_short_dry': 'جافة',
      'skin_short_normal': 'عادية',
      'skin_short_combination': 'مختلطة',
      'progress_title': 'تقدم بشرتك',
      'your_skin_score': 'نتيجة بشرتك',
      'scanned_on': 'فحص {date}',
      'out_of_100': 'من ١٠٠',
      'points_up': 'زادت {n} نقاط',
      'points_down': 'قلّت {n} نقاط',
      'points_same': 'زي ما هي',
      'n_points': '{n} نقطة',
      'first_scan': 'أول فحص',
      'score_trend': 'تطوّر نتيجة بشرتك',
      'concern_improved': '{name} قلّت',
      'history_title': 'سجل تحليلات البشرة',
      'history_count': '{n} تحليلات',
      'history_summary': '{n} تحليلات، آخرها {date}',
      'concerns_visible_0': 'مفيش مشاكل ظاهرة',
      'concerns_visible_1': 'مشكلة واحدة ظاهرة',
      'concerns_visible_2': 'مشكلتان ظاهرتان',
      'concerns_visible_n': '{n} مشاكل ظاهرة',
      'no_analyses_title': 'لسه مفيش تحليلات',
      'no_analyses_msg': 'اعملي أول تحليل لبشرتك عشان تشوفي تقدمك هنا.',
      'chart_need_two': 'محتاجين تحليلين على الأقل عشان نرسم التطور.',
      'month_1': 'يناير',
      'month_2': 'فبراير',
      'month_3': 'مارس',
      'month_4': 'أبريل',
      'month_5': 'مايو',
      'month_6': 'يونيو',
      'month_7': 'يوليو',
      'month_8': 'أغسطس',
      'month_9': 'سبتمبر',
      'month_10': 'أكتوبر',
      'month_11': 'نوفمبر',
      'month_12': 'ديسمبر',
      'routine_needs_scan_title': 'لسه مفيش روتين',
      'routine_needs_scan_msg': 'اعملي تحليل لبشرتك الأول، وهنعملك الروتين من النتيجة.',
      'routine_needs_scan_btn': 'حلّلي بشرتك',
      'try_again': 'حاولي تاني',
      'err_no_face_title': 'مفيش وش في الصورة',
      'err_no_face_msg': 'من فضلك صوّري صورة واضحة لوشك.',
      'err_multiple_faces_title': 'أكتر من وش',
      'err_multiple_faces_msg': 'من فضلك صوّري وش واحد بس.',
      'err_blurry_title': 'الصورة مش واضحة',
      'err_blurry_msg': 'ثبّتي الموبايل وصوّري تاني.',
      'err_too_dark_title': 'الصورة ضلمة',
      'err_too_dark_msg': 'روحي مكان فيه إضاءة أحسن وصوّري تاني.',
      'err_too_bright_title': 'الصورة منورة أوي',
      'err_too_bright_msg': 'ابعدي عن الإضاءة المباشرة وصوّري تاني.',
      'err_face_too_small_title': 'الوش صغير',
      'err_face_too_small_msg': 'قرّبي من الكاميرا.',
      'err_low_resolution_title': 'جودة الصورة قليلة',
      'err_low_resolution_msg': 'من فضلك استخدمي صورة بجودة أعلى.',
      'err_ai_failed_title': 'فشل التحليل',
      'err_ai_failed_msg': 'حصلت مشكلة أثناء التحليل، حاولي تاني.',
      'err_model_quota_exceeded_title': 'التحليل مشغول',
      'err_model_quota_exceeded_msg': 'فيه ضغط على التحليل دلوقتي، حاولي بعد شوية.',
      'err_network_title': 'مفيش اتصال',
      'err_network_msg': 'مش قادرين نوصل للسيرفر. اتأكدي من الإنترنت وحاولي تاني.',
      'err_timeout_title': 'التحليل اتأخر',
      'err_timeout_msg': 'السيرفر اتأخر في الرد، حاولي تاني.',
      'err_server_title': 'مشكلة في السيرفر',
      'err_server_msg': 'حصلت مشكلة عندنا، حاولي تاني.',
      'err_unknown_title': 'الصورة مش مناسبة',
      'err_unknown_msg': 'من فضلك جرّبي صورة تانية.',
      'step_treatment': 'علاج',
      'step_moisturizer': 'ترطيب',
      'step_protect': 'واقي شمس',
      'usage_warning': 'تنبيه الاستخدام',
      'favorite_failed': 'ما قدرناش نحدّث المفضلة، حاولي تاني',
      'pores': 'المسام الواسعة',

      // Onboarding 2
      'onb2_title': 'بشرتك\nروتينك',
      'onb2_desc_before': 'يحوّل ',
      'onb2_desc_after':
          ' نتيجة تحليل بشرتك إلى\nروتين صباحي ومسائي مخصص،\nبخطوات بسيطة تناسب احتياج بشرتك.',

      // Results
      'your_result': 'نتيجة بشرتك',
      'your_skin_type': 'نوع بشرتك',
      'oily_skin': 'بشرة دهنية',
      'dry_skin': 'بشرة جافة',
      'normal_skin': 'بشرة عادية',
      'combination_skin': 'بشرة مختلطة',
      'sensitive_skin': 'بشرة حساسة',
      'detected_concerns': 'المشاكل المكتشفة',
      'concerns_found': '{n} مشاكل',
      'high': 'مرتفع',
      'medium': 'متوسط',
      'low': 'منخفض',
      'view_routine': 'عرض الروتين',
      'retake_scan': 'إعادة الفحص',
      'disclaimer': 'معلومات تجميلية وليست تشخيصاً طبياً.',
      'no_concerns_found': 'مفيش مشاكل واضحة، بشرتك كويسة',

      // Onboarding 3
      'onb3_title': 'بشرتك تتألق\nأسبوعاً بعد أسبوع',
      'skin_progress': 'تقدّم بشرتك',
      'rough_skin': 'بشرة خشنة',
      'getting_better': 'تتحسّن ←',
      'glowing_skin': 'بشرة متألقة',
      'weekly_checkins': 'متابعتك الأسبوعية',
      'whats_getting_better': 'ما الذي يتحسّن؟',
      'fewer_blackheads': 'رؤوس سوداء أقل',
      'fewer_breakouts': 'حبوب أقل',
      'lighter_dark_spots': 'بقع داكنة أفتح',
      'week_n': 'الأسبوع {n}',
      'get_started': 'ابدأ الآن',

      // Shelf
      'shelf_cleanse': '01 · تنظيف',
      'shelf_treat': '02 · علاج',
      'shelf_restore': '03 · ترميم',

      // Scan card
      'btn_take_photo': 'التقاط صورة',
      'btn_upload': 'رفع صورة',

      // Tips
      'tips_title': 'نصائح التصوير',
      'tip_light': 'ضوء طبيعي',
      'tip_light_sub': 'قرب النافذة',
      'tip_nomakeup': 'بدون مكياج',
      'tip_nomakeup_sub': 'بشرة نظيفة',
      'tip_face': 'الوجه للأمام',
      'tip_face_sub': 'نظرة مباشرة',
      'photos_private': 'صورك تبقى خاصة',

      // Routine mini card
      'steps_progress': '{done} من {total} خطوات',

      // Nav bar
      'nav_progress': 'التقدم',
      'nav_profile': 'حسابي',

      // Login
      'login_title': 'اهلاً\nبعودتك',
      'login_sub': 'القليل من العناية، كل يوم.',
      'enter_email': 'أدخل بريدك الإلكتروني',
      'enter_password': 'أدخل كلمة المرور',
      'valid_email': 'أدخل بريدًا إلكترونيًا صحيحًا',
      'password_required': 'أدخل كلمة المرور',
      'or_continue': 'أو تابع باستخدام',
      'continue_google': 'Google',
      'private_tagline': 'خاص. شخصي. دائمًا لك.',
      'create_an_account': 'إنشاء حساب',
      'welcome_toast': 'أهلاً بك! ✅',
      'welcome_back_toast': 'مرحبًا بعودتك! ✅',
      'login_failed': 'فشل تسجيل الدخول',
      'google_failed': 'فشل تسجيل الدخول عبر Google',
      'google_token_failed': 'تعذّر الحصول على رمز Google',
      'google_error': 'خطأ في تسجيل الدخول عبر Google',

      // Register
      'create_your_account': 'أنشاء حساب',
      'start_routine_sub': 'رحلتك نحو بشرة صحية',
      'full_name': 'الاسم الكامل',
      'enter_name': 'أدخل اسمك',
      'confirm_password': 'تأكيد كلمة المرور',
      'confirm_password_hint': 'أكدي كلمة المرور',
      'at_least_8': '8 أحرف على الأقل',
      'passwords_dont_match': 'كلمتا المرور غير متطابقتين',
      'agree_terms': 'إنشاء الحساب يعني الموافقة على ',
      'terms_privacy': 'الشروط وسياسة الخصوصية',
      'agree_required': 'من فضلك وافق على الشروط وسياسة الخصوصية',
      'something_wrong': 'حدث خطأ ما',

      // Product Details
      'product_details': 'تفاصيل المنتج',
      'key_ingredients': 'المكونات الرئيسية',
      'view_all_ingredients': 'عرض كل المكونات >',
      'buy_now': 'اشتري الآن',
      'similar_products': 'منتجات مشابهة',
      'add_to_favorites': 'أضف للمفضلة',
      'remove_from_favorites': 'إزالة من المفضلة',
      'back': 'رجوع',

      // Forgot Password
      'forgot_your_password': 'هل نسيت كلمة المرور؟',
      'forgot_subtitle':
          'لا تقلق. أدخل بريدك الإلكتروني وسنرسل لك\nرمزًا مكونًا من 6 أرقام لإعادة تعيينها.',
      'email_hint_example': 'sarah@example.com',
      'enter_email_required': 'من فضلك أدخل بريدك الإلكتروني',
      'send_code': 'إرسال الرمز',
      'back_to_login': 'العودة لتسجيل الدخول',
      'data_safe': 'بياناتك آمنة معنا',
      'failed_send_code': 'فشل إرسال الرمز',

      // Verify Code
      'check_your_email': 'تحقق من بريدك الالكتروني',
      'we_sent_code_to': 'أرسلنا رمزًا مكونًا من 6 أرقام إلى\n',
      'resend_code_in': 'إعادة الإرسال خلال ',
      'resend_code': 'إعادة إرسال الرمز',
      'sending': 'جارٍ الإرسال...',
      'new_code_sent': 'تم إرسال رمز جديد! ✅',
      'failed_to_resend': 'فشل إعادة الإرسال',
      'code_expired': 'انتهت صلاحية الرمز. من فضلك اطلب رمزًا جديدًا.',
      'account_created': 'تم إنشاء الحساب بنجاح! ✅',
      'verification_failed': 'فشل التحقق',
      'verify': 'تحقق',
      'wrong_email': 'بريد خاطئ؟ ',
      'change_it': 'تغيير البريد الالكتروني',

      // Reset Password
      'create_new_password': 'إنشاء كلمة مرور جديدة',
      'reset_password_subtitle':
          'يفضل ان تكون قوية ومختلفة عن\nكلمة المرور السابقة.',
      'new_password': 'كلمة المرور الجديدة',
      'please_enter_password': 'من فضلك أدخل كلمة المرور',
      'use_at_least_8': 'استخدم 8 أحرف على الأقل',
      'please_confirm_password': 'من فضلك أكد كلمة المرور',
      'reset_password': 'إعادة تعيين كلمة المرور',
      'password_reset_success': 'تم إعادة تعيين كلمة المرور بنجاح! ✅',
      'failed_reset_password': 'فشل إعادة تعيين كلمة المرور',
      'strength_weak': 'ضعيفة',
      'strength_fair': 'مقبولة',
      'strength_good': 'جيدة',
      'strength_strong': 'قوية',

      // Routine products
      'price_fmt': '{n}جنيه',
      'p_step_cleanse': 'الخطوة ٠١ · تنظيف',
      'p_step_treat': 'الخطوة ٠٢ · علاج',
      'p_step_moisturize': 'الخطوة ٠٣ · ترطيب',
      'p_cleanser_name': 'منظف لطيف',
      'p_cleanser_desc': 'يزيل الزيوت الزائدة والرؤوس السوداء',
      'p_serum_name': 'سيروم العناية اليومية',
      'p_serum_desc': 'يستهدف حب الشباب والبقع الداكنة',
      'p_cream_name': 'كريم الترميم',
      'p_cream_desc': 'ترطيب خالٍ من الزيوت للبشرة الدهنية',

      'analyzing_title': 'تحليل بشرتك',
      'an_step_done': 'تم تحديد نوع البشرة',
      'an_step_blackheads': 'جارٍ كشف الرؤوس السوداء...',
      'an_step_darkspots': 'فحص البقع الداكنة...',
      'ai_progress': 'جارٍ التحليل بالذكاء الاصطناعي',
      'photo_private': 'صورتك تبقى خاصة',

      // Questionnaire steps 2-4
      'allergy_title': 'هل لديك حساسية من مكونات؟',
      'allergy_none': 'لا توجد حساسية أعرفها',
      'allergy_alcohol': 'كحول',
      'allergy_vitamin_c': 'فيتامين سي',
      'allergy_aha': 'أحماض AHA',
      'allergy_sulfates': 'سلفات',
      'allergy_parabens': 'بارابين',
      'allergy_essential_oils': 'زيوت عطرية',
      'allergy_other_hint': 'أخرى: اسم المكوّن',
      'allergy_disclaimer':
          'الاستبعاد يعتمد على المكونات المسجّلة لدينا، ويُفضّل مراجعة قائمة المكونات على العبوة وتجربة المنتج على مساحة صغيرة قبل الاستخدام.',
      'products_title': 'ما الذي تستخدمه حاليًا؟',
      'products_subtitle': 'يمكن اختيار أكثر من منتج.',
      'product_cleanser': 'غسول الوجه',
      'product_cleanser_sub': 'تنظيف',
      'product_serum': 'سيروم',
      'product_serum_sub': 'علاج',
      'product_moisturizer': 'مرطب',
      'product_moisturizer_sub': 'ترطيب',
      'product_sunscreen': 'واقي الشمس',
      'product_sunscreen_sub': 'حماية',
      'product_none': 'لا أستخدم أي منتج',
      'summary_title': 'جاهزون لإعداد روتينك',
      'summary_subtitle': 'الإجابات قابلة للتعديل في أي وقت من حسابك.',
      'summary_goal': 'الهدف',
      'summary_allergies': 'الحساسية',
      'summary_products': 'المنتجات الحالية',
      'summary_edit': 'تعديل',
      'summary_build': 'تجهيز الروتين',
      'list_separator': '، ',

      // Skin Goal
      'goal_title': 'ما هدفك من العناية بالبشرة؟',
      'goal_subtitle': 'سنرتّب روتينك وفق هذا الهدف، ويمكن تغييره في أي وقت.',
      'goal_acne': 'حب الشباب والبثور',
      'goal_acne_sub': 'تقليل الحبوب وآثارها',
      'goal_even_tone': 'توحيد لون البشرة',
      'goal_even_tone_sub': 'تفتيح البقع الداكنة',
      'goal_wrinkles': 'التجاعيد وخطوط الوجه',
      'goal_wrinkles_sub': 'مظهر أكثر شبابًا',
      'goal_shine': 'التحكم في اللمعان',
      'goal_shine_sub': 'بشرة متوازنة ومسام أنظف',
      'goal_hydration': 'ترطيب البشرة',
      'goal_hydration_sub': 'نعومة وراحة طوال اليوم',

      // Questions Flow
      'q_age_title': 'عندك كام سنة؟',
      'q_age_subtitle':
          'البشرة بتتغير مع العمر، فده هيساعدنا نظبط التحليل بتاعك.',
      'q_age_18_24': '١٨–٢٤',
      'q_age_25_34': '٢٥–٣٤',
      'q_age_35_44': '٣٥–٤٤',
      'q_age_45_plus': '٤٥+',

      'q_concerns_title': 'إيه أكتر حاجة مضايقاكي في بشرتك؟',
      'q_concerns_subtitle': 'اختاري لحد ٣ حاجات والـ AI هيركز عليهم.',
      'q_concern_acne': 'حب الشباب',
      'q_concern_wrinkles': 'التجاعيد',
      'q_concern_dark_spots': 'البقع الداكنة',
      'q_concern_dryness': 'الجفاف',
      'q_concern_oiliness': 'الدهنية',
      'q_concern_sensitivity': 'الحساسية',

      'q_allergies_title': 'عندك حساسية من أي مكون؟',
      'q_allergies_subtitle': 'هنبعدهم عن التوصيات بتاعتك.',
      'q_allergy_retinol': 'ريتينول',
      'q_allergy_fragrance': 'عطور',
      'q_allergy_salicylic': 'حمض الساليسيليك',
      'q_allergy_none': 'مفيش',

      'q_step_of': 'الخطوة {current} من {total}',
      'q_next': 'التالي',
      'q_finish': 'إنهاء',
      'q_back': 'رجوع',
    },
  };

  static String get(String key, String languageCode) {
    return _localizedValues[languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();
}

extension TranslateX on BuildContext {
  String tr(String key) =>
      AppStrings.get(key, watch<LocaleProvider>().languageCode);

  String trRead(String key) =>
      AppStrings.get(key, read<LocaleProvider>().languageCode);

  /// بيحوّل الأرقام لعربي (٠١٢٣٤٥٦٧٨٩) لما اللغة عربي، وبيسيبها زي ما هي في الإنجليزي.
  /// للاستخدام جوه build() بس (لأنه بيستخدم watch).
  String digits(Object n) {
    final s = '$n';
    if (watch<LocaleProvider>().languageCode != 'ar') return s;
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    return s.replaceAllMapped(RegExp(r'\d'), (m) => arabic[int.parse(m[0]!)]);
  }
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppStrings> load(Locale locale) async => AppStrings._();

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}
