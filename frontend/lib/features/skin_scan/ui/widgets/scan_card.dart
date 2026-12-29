import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart'; // 👈
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/features/skin_scan/ui/widgets/scan_avatar.dart';

class ScanCard extends StatelessWidget {
  const ScanCard({
    super.key,
    required this.onTakePhoto,
    required this.onUpload,
    this.busy = false,
  });

  final VoidCallback onTakePhoto;
  final VoidCallback onUpload;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Figma: كارت أبيض، حدود #ECE9F5، زوايا 30، ظل بنفسجي خفيف جداً
      padding: const EdgeInsets.fromLTRB(23, 36, 23, 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.fieldBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4B2E83).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const ScanAvatar(size: 100),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: busy ? null : onTakePhoto,
                    child: Ink(
                      height: 48,
                      decoration: BoxDecoration(
                        // Figma: بنفسجي من ناحية الصورة → روز
                        gradient: const LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: [Color(0xFF8B4CEF), Color(0xFFED4880)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Center(
                        child: busy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.photo_camera_outlined,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    context.tr('btn_take_photo'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: busy ? null : onUpload,
                    child: Ink(
                      height: 47,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(
                            0xFF8B4CEF,
                          ).withValues(alpha: 0.45),
                        ),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.image_outlined,
                              color: AppColors.brandPurple, // 👈
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              context.tr('btn_upload'),
                              style: const TextStyle(
                                color: AppColors.brandPurple, // 👈
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
