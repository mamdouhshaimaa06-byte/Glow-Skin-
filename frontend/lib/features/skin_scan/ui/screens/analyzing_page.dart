import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/features/skin_scan/logic/skin_scan_controller.dart';
import 'package:glow_skin/features/skin_scan/ui/screens/results_page.dart';
import 'package:glow_skin/features/skin_scan/ui/widgets/analysis_check_item.dart';
import 'package:glow_skin/features/skin_scan/ui/widgets/scan_face_mesh.dart';

/// شاشة "تحليل بشرتك" (Figma: 06 تحليل البشرة - ٦ فحوصات).
/// صورة المستخدم فوق + شبكة الوش وخط المسح، وتحت شيت فيه الـ 6 فحوصات.
/// الفحوصات بتمشي مع شريط وهمي لحد ما رد السيرفر يوصل (SD-06).
class AnalyzingPage extends StatefulWidget {
  final File image;
  const AnalyzingPage({super.key, required this.image});

  @override
  State<AnalyzingPage> createState() => _AnalyzingPageState();
}

class _AnalyzingPageState extends State<AnalyzingPage>
    with SingleTickerProviderStateMixin {
  /// الفحوصات بالترتيب (الصف الأول ثم التاني)
  static const _checks = [
    ('assets/images/analysis_skin_type.png', 'chk_skin_type'),
    ('assets/images/analysis_acne.png', 'acne'),
    ('assets/images/analysis_blackheads.png', 'blackheads'),
    ('assets/images/analysis_pores.png', 'chk_pores'),
    ('assets/images/analysis_wrinkles.png', 'wrinkles'),
    ('assets/images/analysis_dark_spots.png', 'dark_spots'),
  ];

  /// ارتفاع محتوى الشيت اللي تحت (من غير مساحة زرار الموبايل)
  static const double _sheetBody = 318;

  late final AnimationController _scanCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  double _progress = 0.0;
  bool _cancelled = false;
  Timer? _timer;

  int get _currentStep =>
      (_progress * _checks.length).floor().clamp(0, _checks.length);

  double get _stepValue => _progress * _checks.length - _currentStep;

  @override
  void initState() {
    super.initState();
    _startAnalysis();
  }

  void _startAnalysis() async {
    // شريط وهمي: بيقف عند 95% لحد ما الرد يوصل
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (_progress < 0.95) setState(() => _progress += 0.004);
    });

    // طلب واحد: فحص الجودة + الموديلين (SD-06)
    final outcome = await SkinScanController.analyze(widget.image);

    if (!mounted || _cancelled) return;
    _timer?.cancel();

    // 401: ApiClient رجّع Login بالفعل
    if (outcome.sessionExpired) return;
    if (outcome.result == null) {
      _showQualityErrorDialog(outcome.errorCode ?? 'unknown');
      return;
    }
    final analysis = outcome.result!;

    // كل الفحوصات تبقى خضرا لحظة قبل النتيجة
    setState(() => _progress = 1.0);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted || _cancelled) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultsPage(
          image: widget.image,
          skinType: analysis.skinType,
          concerns: analysis.concerns,
        ),
      ),
    );
  }

  void _cancel() {
    _cancelled = true;
    _timer?.cancel();
    Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
  }

  /// رسالة لكل سبب: رفض الصورة (422) أو مشكلة اتصال أو سيرفر (SD-06)
  void _showQualityErrorDialog(String code) {
    const known = {
      'no_face',
      'multiple_faces',
      'blurry',
      'too_dark',
      'too_bright',
      'face_too_small',
      'low_resolution',
      'ai_failed',
      'model_quota_exceeded',
      'network',
      'timeout',
      'server',
    };
    final key = known.contains(code) ? code : 'unknown';
    final title = context.tr('err_${key}_title');
    final message = context.tr('err_${key}_msg');

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/home',
                (route) => false,
              );
            },
            child: Text(context.tr('try_again')),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scanCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final sheetH = _sheetBody + pad.bottom;

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: Stack(
        children: [
          // ───── صورة المستخدم (الشيت بيغطي آخر 32 منها) ─────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: sheetH - 32,
            child: _buildPhoto(),
          ),

          // ───── العنوان + زرار القفل ─────
          Positioned(
            top: pad.top + 12,
            left: 20,
            right: 20,
            child: _buildHeader(),
          ),

          // ───── الشيت ─────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: sheetH,
            child: _buildSheet(pad.bottom),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            context.tr('analyzing_title'),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.titleDark,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: GestureDetector(
              onTap: _cancel,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.fieldBorder),
                ),
                child: const Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: AppColors.titleDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoto() {
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight;
        return AnimatedBuilder(
          animation: _scanCtrl,
          builder: (context, _) {
            // خط المسح بيلف على الوش من فوق لتحت ويرجع
            final scan =
                0.42 + 0.5 * Curves.easeInOut.transform(_scanCtrl.value);
            final appear = (_progress * 8).clamp(0.0, 1.0);
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.file(widget.image, fit: BoxFit.cover),
                // تفتيح خفيف فوق عشان العنوان يتقري على أي صورة
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment(0, -0.55),
                      colors: [Color(0x99F8F7FC), Color(0x00F8F7FC)],
                    ),
                  ),
                ),
                CustomPaint(
                  painter: ScanFaceMeshPainter(scan: scan, appear: appear),
                ),
                Positioned(
                  top: scan * h - 91,
                  left: 0,
                  right: 0,
                  child: Opacity(opacity: appear, child: const ScanLine()),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSheet(double bottomInset) {
    CheckState stateOf(int i) => i < _currentStep
        ? CheckState.done
        : i == _currentStep
        ? CheckState.current
        : CheckState.pending;

    Widget row(int from) => Row(
      children: [
        for (var i = from; i < from + 3; i++)
          Expanded(
            child: AnalysisCheckItem(
              asset: _checks[i].$1,
              label: context.tr(_checks[i].$2),
              state: stateOf(i),
              value: _stepValue,
            ),
          ),
      ],
    );

    return Container(
      padding: EdgeInsets.fromLTRB(20, 22, 20, 16 + bottomInset),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4B2E83).withValues(alpha: 0.16),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ───── نفحص الآن ─────
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: Row(
              children: [
                AnimatedBuilder(
                  animation: _scanCtrl,
                  builder: (context, _) => Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.scanNowTitle.withValues(
                        alpha: 0.10 + 0.15 * _scanCtrl.value,
                      ),
                    ),
                    child: Container(
                      width: 11,
                      height: 11,
                      decoration: const BoxDecoration(
                        color: Color(0xFFED4880),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  context.tr('scan_now'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.scanNowTitle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ───── الـ 6 فحوصات ─────
          row(0),
          const SizedBox(height: 14),
          row(3),
          const Spacer(),

          // ───── صورتك تبقى خاصة ─────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_rounded,
                size: 14,
                color: Color(0xFF8B7FA8),
              ),
              const SizedBox(width: 6),
              Text(
                context.tr('photo_private'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.subtitleGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
