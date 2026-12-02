import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/services/api_service.dart';
import 'package:glow_skin/core/widgets/app_background.dart'; // 👈
import 'package:glow_skin/core/widgets/app_logo.dart';
import 'package:glow_skin/features/scan/domain/entities/skin_analysis_result.dart';
import 'package:glow_skin/features/scan/presentation/screens/results_page.dart';

class AnalyzingPage extends StatefulWidget {
  final File image;
  const AnalyzingPage({super.key, required this.image});

  @override
  State<AnalyzingPage> createState() => _AnalyzingPageState();
}

class _AnalyzingPageState extends State<AnalyzingPage> {
  static const bool _showMesh = true;
  bool _cancelled = false; // 👈 جديد

  static const _barGradient = LinearGradient(
    begin: AlignmentDirectional.centerStart,
    end: AlignmentDirectional.centerEnd,
    colors: [AppColors.scanProgressStart, AppColors.scanProgressEnd],
  );

  double _progress = 0.0;
  int _currentStep = 0;
  Timer? _timer;

  static const _stepKeys = [
    'an_step_done',
    'an_step_blackheads',
    'an_step_darkspots',
  ];

  @override
  void initState() {
    super.initState();
    _startAnalysis();
  }

  void _startAnalysis() async {
    // أنيميشن التحميل
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_progress < 1.0) {
        setState(() {
          _progress += 0.005;
          if (_progress < 0.34) {
            _currentStep = 0;
          } else if (_progress < 0.67) {
            _currentStep = 1;
          } else {
            _currentStep = 2;
          }
        });
      } else {
        timer.cancel();
      }
    });

    print('🔍 [Analyze] ========== START ==========');
    print('🔍 [Analyze] Starting quality check...');

    // 1. Quality Check (من الباك)
    final qualityResult = await ApiService.checkQuality(widget.image);

    print('🔍 [Analyze] Quality result: $qualityResult');
    print('🔍 [Analyze] mounted: $mounted, cancelled: $_cancelled');

    if (!mounted || _cancelled) {
      print('🔍 [Analyze] RETURNING (mounted or cancelled)');
      return;
    }
    _timer?.cancel();

    // 👇 2. تحققي من success و data.ok (الاتنين)
    if (!qualityResult['success'] ||
        qualityResult['data'] == null ||
        qualityResult['data']['ok'] != true) {
      final code = qualityResult['data']?['code'] ?? 'unknown';
      print('🔍 [Analyze] Quality failed: $code');
      _showQualityErrorDialog(code);
      return;
    }

    print('🔍 [Analyze] Quality OK, waiting 800ms...');

    // 3. لو نجح، كملي بالبيانات الوهمية
    await Future.delayed(const Duration(milliseconds: 800));

    print(
      '🔍 [Analyze] After delay, mounted: $mounted, cancelled: $_cancelled',
    );

    if (!mounted || _cancelled) {
      print('🔍 [Analyze] RETURNING after delay');
      return;
    }

    print('🔍 [Analyze] Navigating to ResultsPage...');

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultsPage(
          image: widget.image,
          skinType: 'oily',
          score: 85,
          concerns: [
            SkinConcern('Acne', 87),
            SkinConcern('Blackheads', 74),
            SkinConcern('Dark Spots', 81),
          ],
        ),
      ),
    );

    print('🔍 [Analyze] ========== END ==========');
  }

  void _cancel() {
    _cancelled = true; // 👈 منع أي كود بعد الإلغاء
    _timer?.cancel();
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home',
      (route) => false, // 👈 يروح للـ Home
    );
  }

  void _showQualityErrorDialog(String code) {
    String title;
    String message;

    switch (code) {
      case 'no_face':
        title = 'مفيش وش في الصورة';
        message = 'من فضلك ارفعي صورة واضحة لوشك (مش أي حاجة تانية).';
        break;
      case 'multiple_faces':
        title = 'أكتر من وش';
        message = 'من فضلك ارفعي صورة لوش واحد بس.';
        break;
      case 'blurry':
        title = 'الصورة مش واضحة';
        message = 'من فضلك ارفعي صورة أوضح.';
        break;
      case 'too_dark':
        title = 'الصورة ضلمة';
        message = 'من فضلك ارفعي صورة في إضاءة أحسن.';
        break;
      case 'too_bright':
        title = 'الصورة منورة أوي';
        message = 'من فضلك ارفعي صورة في إضاءة أحسن.';
        break;
      case 'face_too_small':
        title = 'الوش صغير';
        message = 'من فضلك اقربي من الكاميرا.';
        break;
      case 'low_resolution':
        title = 'جودة الصورة قليلة';
        message = 'من فضلك ارفعي صورة بجودة أعلى.';
        break;
      default:
        title = 'الصورة مش مناسبة';
        message = 'من فضلك ارفعي صورة تانية.';
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx); // يقفل الـ Dialog
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/home',
                (route) => false, // يمسح كل الصفحات اللي ورا
              );
            },
            child: const Text('حاول تاني'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final percent = (_progress.clamp(0.0, 1.0) * 100).toInt();
    final percentText = '${context.digits(percent)}%';

    // 👇 لفينا الصفحة بـ AppBackground
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 12),
                if (isRtl)
                  Row(
                    children: [
                      Expanded(child: _buildTitle()),
                      _buildCancelButton(),
                    ],
                  )
                else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const AppLogo(fontSize: 22),
                      _buildCancelButton(),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _buildTitle(),
                  ),
                ],
                const SizedBox(height: 16),

                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 250),
                      child: _buildPhoto(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                  decoration: BoxDecoration(
                    color: AppColors.surface, // 👈
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadowPurple, // 👈
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...List.generate(_stepKeys.length, _buildStep),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.tr('ai_progress'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              color: AppColors.hint,
                            ),
                          ),
                          Text(
                            percentText,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.titleDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildProgressBar(),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 16,
                      color: AppColors.labelPurple,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      context.tr('photo_private'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.labelPurple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      context.tr('analyzing_title'),
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: AppColors.titleDark,
      ),
    );
  }

  Widget _buildCancelButton() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _cancel,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.85), // 👈
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowPurple, // 👈
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          context.tr('cancel'),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.titleDark,
          ),
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    return AspectRatio(
      aspectRatio: 0.86,
      child: LayoutBuilder(
        builder: (context, c) {
          final h = c.maxHeight;
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brandPurple.withValues(alpha: 0.18), // 👈
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(widget.image, fit: BoxFit.cover),
                  if (_showMesh) CustomPaint(painter: _MeshPainter(_progress)),
                  Positioned(
                    top: (h * _progress).clamp(0.0, h - 3),
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: _barGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brandPurple.withValues(
                              alpha: 0.6,
                            ), // 👈
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep(int index) {
    final isDone = index < _currentStep;
    final isCurrent = index == _currentStep;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone
                  ? AppColors
                        .scanStepDoneBg // 👈
                  : Colors.transparent,
              border: isDone
                  ? null
                  : Border.all(
                      color: isCurrent
                          ? AppColors.brandPurple
                          : AppColors.scanStepOffBorder, // 👈
                      width: 2,
                    ),
            ),
            child: isDone
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: AppColors.scanStepDoneIcon, // 👈
                  )
                : isCurrent
                ? const Center(
                    child: Icon(
                      Icons.circle,
                      size: 10,
                      color: AppColors.brandPurple,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.tr(_stepKeys[index]),
              style: TextStyle(
                fontSize: isCurrent ? 18 : 14,
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
                color: isDone
                    ? AppColors.hint
                    : isCurrent
                    ? AppColors.titleDark
                    : AppColors.scanStepOffBorder, // 👈
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final x = (w * _progress).clamp(0.0, w);
        return SizedBox(
          height: 22,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 7,
                height: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.scanProgressTrack, // 👈
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              PositionedDirectional(
                start: 0,
                top: 7,
                height: 8,
                width: x,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: _barGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              PositionedDirectional(
                start: (x - 11).clamp(0.0, w - 22),
                top: 0,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.surface, // 👈
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.brandPurple, width: 3),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MeshPainter extends CustomPainter {
  _MeshPainter(this.progress);
  final double progress;

  // ... (باقي الكود زي ما هو، بس غير الألوان لـ AppColors)
  static const _top = Offset(.50, .25);
  // ... (باقي النقاط زي ما هي)

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = (progress * 4).clamp(0.0, 1.0);
    if (opacity == 0) return;

    Offset p(Offset o) => Offset(o.dx * size.width, o.dy * size.height);

    final line = Paint()
      ..color = AppColors.surface
          .withValues(alpha: opacity) // 👈
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // ... (باقي الكود زي ما هو)

    final fill = Paint()
      ..color = AppColors.surface.withValues(alpha: opacity); // 👈
    final ring = Paint()
      ..color = AppColors.brandPurple
          .withValues(alpha: opacity) // 👈
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    // ... (باقي الكود زي ما هو)
  }

  @override
  bool shouldRepaint(covariant _MeshPainter old) => old.progress != progress;
}
