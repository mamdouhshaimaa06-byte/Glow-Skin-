import 'dart:io';

import 'package:flutter/material.dart';
import 'package:glow_skin/features/skin_scan/external/photo_picker_service.dart';
import 'package:glow_skin/features/skin_scan/ui/screens/analyzing_page.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';
import 'package:permission_handler/permission_handler.dart';

/// SkinScan module → UI: بداية التحليل (SD-06 خطوات 1 لـ 5):
/// إذن الكاميرا → اختيار الصورة (PhotoPickerService بيصغّرها لـ 1600) → AnalyzingPage.
/// أي شاشة (زي الرئيسية) بتنادي startSkinScan بس، ومش محتاجة تعرف التفاصيل.
Future<void> startSkinScan(BuildContext context, PhotoSource source) async {
  if (source == PhotoSource.camera && !await _cameraAllowed(context)) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.trRead('cam_required_snack')),
        backgroundColor: AppColors.error,
      ),
    );
    return;
  }

  try {
    final path = await PhotoPickerService().pick(source);
    if (path == null || !context.mounted) return; // قفلت الكاميرا من غير تصوير
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AnalyzingPage(image: File(path))),
    );
  } on PhotoPickerException {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.trRead(
            source == PhotoSource.camera ? 'cam_open_fail' : 'gallery_open_fail',
          ),
        ),
      ),
    );
  }
}

Future<bool> _cameraAllowed(BuildContext context) async {
  var status = await Permission.camera.status;

  if (status.isPermanentlyDenied) {
    if (!context.mounted) return false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.trRead('cam_needed_title')),
        content: Text(ctx.trRead('cam_needed_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.trRead('cancel')),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: Text(ctx.trRead('open_settings')),
          ),
        ],
      ),
    );
    return false;
  }

  if (status.isDenied) {
    if (!context.mounted) return false;
    final ask = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.trRead('cam_access_title')),
        content: Text(ctx.trRead('cam_access_body')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.trRead('not_now')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.trRead('allow')),
          ),
        ],
      ),
    );
    if (ask != true) return false;
    status = await Permission.camera.request();
  }
  return status.isGranted;
}
