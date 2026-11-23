import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈
import 'package:glow_skin/core/localization/app_strings.dart';
import 'scan_avatar.dart';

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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.homeGlass, // 👈
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.homeGlassBorder), // 👈
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPurple.withValues(alpha: 0.1), // 👈
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const ScanAvatar(size: 112),
          const SizedBox(width: 16),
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
                        gradient: AppColors.primaryGradient, // 👈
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
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.homeGlass, // 👈
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.brandPurple.withValues(
                            alpha: .4,
                          ), // 👈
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
