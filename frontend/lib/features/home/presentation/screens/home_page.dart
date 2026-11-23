import 'dart:io';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:glow_skin/core/constants/app_colors.dart';
import 'package:glow_skin/core/localization/app_strings.dart';
import 'package:glow_skin/core/localization/locale_provider.dart';
import 'package:glow_skin/core/widgets/app_background.dart'; // 👈 ضفنا الخلفية الموحدة
import '../../data/photo_picker_service.dart';
import '../../domain/entities/last_analysis.dart';
import '../widgets/home_header.dart';
import '../widgets/home_nav_bar.dart';
import '../widgets/last_analysis_card.dart';
import '../widgets/routine_wide_card.dart';
import '../widgets/scan_card.dart';
import '../widgets/scan_tips.dart';
import 'package:glow_skin/features/scan/presentation/screens/analyzing_page.dart';
import '../widgets/routine_mini_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.userName = 'Malak',
    this.lastAnalysis = defaultLastAnalysis,
    this.onViewAll,
    this.onNavTap,
  });

  final String userName;
  final LastAnalysis? lastAnalysis;
  final VoidCallback? onViewAll;
  final ValueChanged<int>? onNavTap;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _picker = PhotoPickerService();
  bool _busy = false;
  int _tab = 0;

  String _t(String key) =>
      AppStrings.get(key, context.read<LocaleProvider>().languageCode);

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return _t('greet_morning');
    if (h < 18) return _t('greet_afternoon');
    return _t('greet_evening');
  }

  String _arabicDigits(int v) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return v.toString().split('').map((c) => digits[int.parse(c)]).join();
  }

  String _stepsLabel(int done, int total) {
    final isAr = context.read<LocaleProvider>().languageCode == 'ar';
    String n(int v) => isAr ? _arabicDigits(v) : '$v';

    var template = _t('steps_progress');
    if (!template.contains('{done}') || !template.contains('{total}')) {
      template = isAr ? '{done} من {total} خطوات' : '{done} of {total} steps';
    }
    return template
        .replaceAll('{done}', n(done))
        .replaceAll('{total}', n(total));
  }

  Future<bool> _requestCameraPermission() async {
    var status = await Permission.camera.status;

    if (status.isPermanentlyDenied) {
      if (!mounted) return false;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(_t('cam_needed_title')),
          content: Text(_t('cam_needed_body')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_t('cancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                openAppSettings();
              },
              child: Text(_t('open_settings')),
            ),
          ],
        ),
      );
      return false;
    }

    if (status.isDenied) {
      if (!mounted) return false;
      final shouldRequest = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(_t('cam_access_title')),
          content: Text(_t('cam_access_body')),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(_t('not_now')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(_t('allow')),
            ),
          ],
        ),
      );

      if (shouldRequest != true) return false;
      status = await Permission.camera.request();
    }

    return status.isGranted;
  }

  Future<void> _pick(PhotoSource source) async {
    if (_busy) return;

    if (source == PhotoSource.camera) {
      final granted = await _requestCameraPermission();
      if (!granted) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_t('cam_required_snack')),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

    setState(() => _busy = true);

    try {
      final path = await _picker.pick(source);

      // 👇 لو المستخدم قفل الكاميرا من غير تصوير (path == null)
      if (path == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => AnalyzingPage(image: File(path))),
        );
      }
    } on PhotoPickerException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            source == PhotoSource.camera
                ? _t('cam_open_fail')
                : _t('gallery_open_fail'),
          ),
        ),
      );
      if (mounted) setState(() => _busy = false);
    } catch (e) {
      // 👇 أي خطأ تاني
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LocaleProvider>();
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final last = widget.lastAnalysis;

    // 👇 لفينا الـ Scaffold بـ AppBackground
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent, // 👈 شفاف
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
            child: HomeNavBar(
              currentIndex: _tab,
              onTap: (i) {
                if (i == 1) {
                  Navigator.pushNamed(context, '/routine');
                } else if (i == 2) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(_t('progress_soon'))));
                } else if (i == 3) {
                  Navigator.pushNamed(context, '/profile');
                } else if (i == 0) {
                  setState(() => _tab = i);
                }
              },
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HomeHeader(userName: widget.userName),
                const SizedBox(height: 22),
                Text(
                  _greeting,
                  style: TextStyle(
                    fontSize: isRtl ? 15 : 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.homeSlate,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _t('hi_name').replaceAll('{name}', widget.userName),
                  style: TextStyle(
                    fontSize: isRtl ? 34 : 30,
                    fontWeight: FontWeight.w700,
                    color: AppColors.homeInk,
                  ),
                ),
                if (!isRtl) ...[
                  const SizedBox(height: 4),
                  Text(
                    _t('lets_understand'),
                    style: const TextStyle(
                      fontSize: 14.5,
                      color: AppColors.homeSlate,
                    ),
                  ),
                ],
                SizedBox(height: isRtl ? 12 : 18),

                ScanCard(
                  busy: _busy,
                  onTakePhoto: () => _pick(PhotoSource.camera),
                  onUpload: () => _pick(PhotoSource.gallery),
                ),
                const SizedBox(height: 22),

                const ScanTips(),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Text(
                      _t('todays_routine'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.homeInk,
                      ),
                    ),
                    if (!isRtl) ...[
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/routine'),
                        child: Text(
                          _t('open'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandPurple,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: isRtl ? 8 : 12),
                if (isRtl) ...[
                  RoutineWideCard(
                    title: _t('routine_morning'),
                    stepsLabel: _stepsLabel(2, 3),
                    done: 2,
                    total: 3,
                    icon: Icons.wb_sunny_outlined,
                    iconBg: AppColors.routineMorningIconBg,
                    iconColor: AppColors.routineMorningIconColor,
                    onTap: () => Navigator.pushNamed(context, '/routine'),
                  ),
                  const SizedBox(height: 10),
                  RoutineWideCard(
                    title: _t('routine_evening'),
                    stepsLabel: _stepsLabel(0, 3),
                    done: 0,
                    total: 3,
                    icon: Icons.dark_mode_outlined,
                    iconBg: AppColors.routineEveningIconBg,
                    iconColor: AppColors.routineEveningIconColor,
                    onTap: () => Navigator.pushNamed(context, '/routine'),
                  ),
                ] else
                  Row(
                    children: [
                      Expanded(
                        child: RoutineMiniCard(
                          title: _t('routine_morning'),
                          done: 2,
                          total: 4,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RoutineMiniCard(
                          title: _t('routine_evening'),
                          done: 0,
                          total: 4,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 26),

                if (last != null) ...[
                  Row(
                    children: [
                      Text(
                        _t('last_analysis'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.homeInk,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: widget.onViewAll,
                        child: Text(
                          _t('view_all'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LastAnalysisCard(analysis: last),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
