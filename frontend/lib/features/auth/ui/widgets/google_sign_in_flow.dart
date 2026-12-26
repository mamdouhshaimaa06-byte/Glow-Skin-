import 'package:flutter/material.dart';
import 'package:glow_skin/features/auth/logic/auth_controller.dart';

/// UI: بيعرض loading بعد اختيار حساب Google لحد ما السيرفر يرد
Future<Map<String, dynamic>> signInWithGoogle(BuildContext context) async {
  var loadingShown = false;
  final result = await AuthController.googleSignIn(
    onTokenReady: () {
      if (!context.mounted) return;
      loadingShown = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
    },
  );
  if (loadingShown && context.mounted) Navigator.pop(context);
  return result;
}
