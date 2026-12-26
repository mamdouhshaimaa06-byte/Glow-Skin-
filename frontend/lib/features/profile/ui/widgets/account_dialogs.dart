import 'package:flutter/material.dart';
import 'package:glow_skin/features/profile/logic/profile_controller.dart';
import 'package:glow_skin/shared/localization/app_strings.dart';
import 'package:glow_skin/shared/theme/app_colors.dart';

/// SD-14: DeleteAccountDialog. حساب بباسورد لازم يكتب الباسورد (SEC).
/// بيرجّع true لو الحساب اتمسح.
Future<bool> showDeleteAccountDialog(BuildContext context, {required bool hasPassword}) async {
  final password = TextEditingController();
  String? error;
  var busy = false;

  final deleted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(ctx.tr('delete_account')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ctx.tr('delete_account_msg')),
            if (hasPassword) ...[
              const SizedBox(height: 14),
              TextField(
                controller: password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: ctx.tr('delete_confirm_password'),
                  errorText: error,
                ),
              ),
            ] else if (error != null) ...[
              const SizedBox(height: 10),
              Text(error!, style: const TextStyle(color: AppColors.error)),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('cancel')),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: busy
                ? null
                : () async {
                    setState(() {
                      busy = true;
                      error = null;
                    });
                    final r = await ProfileController.deleteAccount(
                      password: hasPassword ? password.text : null,
                    );
                    if (!ctx.mounted) return;
                    if (r['success'] == true) {
                      Navigator.pop(ctx, true);
                    } else {
                      setState(() {
                        busy = false;
                        error = r['code'] == 'wrong_password'
                            ? ctx.trRead('wrong_password')
                            : (r['error'] ?? ctx.trRead('something_wrong')).toString();
                      });
                    }
                  },
            child: busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(ctx.tr('delete')),
          ),
        ],
      ),
    ),
  );
  password.dispose();
  return deleted == true;
}

/// SD-13: تغيير الباسورد
Future<void> showChangePasswordDialog(BuildContext context) async {
  final current = TextEditingController();
  final next = TextEditingController();
  String? error;
  var busy = false;

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(ctx.tr('change_password')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: current,
              obscureText: true,
              decoration: InputDecoration(labelText: ctx.tr('current_password')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: next,
              obscureText: true,
              decoration: InputDecoration(labelText: ctx.tr('new_password'), errorText: error),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: busy ? null : () => Navigator.pop(ctx),
            child: Text(ctx.tr('cancel')),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () async {
                    setState(() {
                      busy = true;
                      error = null;
                    });
                    final r = await ProfileController.changePassword(
                      currentPassword: current.text,
                      newPassword: next.text,
                    );
                    if (!ctx.mounted) return;
                    if (r['success'] == true) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(ctx.trRead('password_changed'))),
                      );
                    } else {
                      setState(() {
                        busy = false;
                        error = (r['error'] ?? ctx.trRead('something_wrong')).toString();
                      });
                    }
                  },
            child: Text(ctx.tr('save')),
          ),
        ],
      ),
    ),
  );
  current.dispose();
  next.dispose();
}
