import 'package:flutter/material.dart';
import 'package:glow_skin/core/constants/app_colors.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: AppColors.bgLight,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.titleDark),
        title: const Text(
          'Privacy Policy',
          style: TextStyle(
            color: AppColors.titleDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'GlowSkin Privacy Policy',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.titleDark,
              ),
            ),
            SizedBox(height: 20),
            Text(
              '1. Data Collection',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.titleDark,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We collect your name, email, and skin images to provide personalized skincare recommendations.',
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: AppColors.hint,
              ),
            ),
            SizedBox(height: 20),
            Text(
              '2. How We Use Your Data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.titleDark,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Your images are processed by our AI model to detect skin type and concerns. We do not share your data with third parties.',
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: AppColors.hint,
              ),
            ),
            SizedBox(height: 20),
            Text(
              '3. Data Storage',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.titleDark,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Images are temporarily stored during analysis and deleted immediately after. Only analysis results (skin type, score) are saved for your progress tracking.',
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: AppColors.hint,
              ),
            ),
            SizedBox(height: 20),
            Text(
              '4. Camera Permission',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.titleDark,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We request camera access only to capture skin images for analysis. You can revoke this permission at any time from your device settings.',
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: AppColors.hint,
              ),
            ),
            SizedBox(height: 20),
            Text(
              '5. Your Rights',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.titleDark,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'You can delete your account and data at any time from the Profile page.',
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: AppColors.hint,
              ),
            ),
            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
