import 'package:flutter/material.dart';
import 'package:glow_skin/app/main_shell.dart';
import 'package:glow_skin/features/analysis_history/logic/history_controller.dart';
import 'package:glow_skin/features/analysis_history/logic/models/progress.dart';
import 'package:glow_skin/features/analysis_history/ui/widgets/skin_progress_card.dart';
import 'package:glow_skin/features/auth/logic/auth_controller.dart';
import 'package:glow_skin/features/routine/logic/routine_summary.dart';
import 'package:glow_skin/features/routine/ui/widgets/routine_period_card.dart';
import 'package:glow_skin/features/skin_scan/external/photo_picker_service.dart';
import 'package:glow_skin/features/skin_scan/ui/scan_launcher.dart';
import 'package:glow_skin/features/skin_scan/ui/widgets/scan_card.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/navigation/app_routes.dart';
import 'package:glow_skin/shared/widgets/app_logo.dart';

/// App Shell → HomePage (Figma: home-ar).
/// بيجمّع كروت من SkinScan و Routine و AnalysisHistory، وكل كارت بيجيب داتته
/// من الـ Logic بتاع الـ module بتاعه، والتلاتة بالتوازي (PERF).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _name = '';
  RoutineSummary? _routine;
  ProgressSummary? _progress;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await Future.wait<Object?>([
      AuthController.savedName(),
      RoutineSummaryLoader.load(),
      ProgressCalculator.load(),
    ]);
    if (!mounted) return;
    setState(() {
      _name = r[0] as String;
      _routine = r[1] as RoutineSummary;
      _progress = r[2] as ProgressSummary?;
    });
  }

  Future<void> _scan(PhotoSource source) async {
    if (_scanning) return;
    setState(() => _scanning = true);
    await startSkinScan(context, source);
    if (mounted) setState(() => _scanning = false);
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return context.tr('greet_morning');
    if (h < 18) return context.tr('greet_afternoon');
    return context.tr('greet_evening');
  }

  void _goToRoutine() => MainShell.goTo(context, MainTab.routine);

  @override
  Widget build(BuildContext context) {
    // الخلفية جاية من MainShell (AppBackground: لون واحد #F8F7FC زي Figma)
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _load,
          color: const Color(0xFF8B4CEF),
          child: ListView(
            // Figma: الكروت على بعد 20 من الحافة، والكلام على بعد 28
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              // ───── الشعار ─────
              const Padding(
                padding: EdgeInsetsDirectional.only(start: 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppLogo(fontSize: 24),
                ),
              ),
              const SizedBox(height: 10),

              // ───── التحية + الجرس ─────
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: const TextStyle(
                              fontSize: 15,
                              color: Color(0xFF5F5975),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context
                                .tr('hello_name')
                                .replaceAll('{name}', _name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1C1530),
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const _Bell(),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // ───── SkinScan ─────
              ScanCard(
                busy: _scanning,
                onTakePhoto: () => _scan(PhotoSource.camera),
                onUpload: () => _scan(PhotoSource.gallery),
              ),
              const SizedBox(height: 20),

              // ───── Routine ─────
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 8),
                child: Text(
                  context.tr('your_routine'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1C1530),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              RoutinePeriodCard(
                evening: false,
                summary: _routine?.morning,
                onTap: _goToRoutine,
              ),
              const SizedBox(height: 11),
              RoutinePeriodCard(
                evening: true,
                summary: _routine?.evening,
                onTap: _goToRoutine,
              ),
              const SizedBox(height: 11),

              // ───── تقدم بشرتك + سلسلة التزامك ─────
              SizedBox(
                height: 131,
                child: Row(
                  children: [
                    Expanded(
                      child: SkinProgressCard(
                        summary: _progress,
                        onTap: () => MainShell.goTo(context, MainTab.progress),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: StreakCard(
                        streak: _routine?.streak ?? 0,
                        week: _routine?.week ?? const [],
                        onTap: _goToRoutine,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// الجرس: للعرض بس (الإشعارات مش شغالة — قرار الفريق)
class _Bell extends StatelessWidget {
  const _Bell();

  @override
  Widget build(BuildContext context) {
    // Figma: دايرة 47 بيضا بحدود #ECE9F5، جرس بنفسجي، ونقطة وردي بحدود بيضا
    return SizedBox(
      width: 47,
      height: 47,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFECE9F5)),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF8B4CEF),
              size: 24,
            ),
          ),
          PositionedDirectional(
            top: 4,
            end: 4,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: const Color(0xFFED4880),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
