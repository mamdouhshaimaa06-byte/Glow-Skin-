import 'dart:io';
import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart'; // 👈

class SkinImageCard extends StatelessWidget {
  final File? image;
  final String skinType;

  const SkinImageCard({super.key, this.image, required this.skinType});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.brandPink, width: 3), // 👈
            boxShadow: [
              BoxShadow(
                color: AppColors.brandPurple.withValues(alpha: 0.2), // 👈
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipOval(
            child: image != null
                ? Image.file(image!, fit: BoxFit.cover)
                : Container(
                    color: AppColors.scanBgSoft, // 👈
                    child: const Icon(
                      Icons.person,
                      size: 60,
                      color: AppColors.scanOrchid, // 👈
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'YOUR SKIN TYPE',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: AppColors.hint, // 👈
          ),
        ),
        const SizedBox(height: 4),
        Text(
          skinType,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: AppColors.scanInk, // 👈
          ),
        ),
      ],
    );
  }
}
