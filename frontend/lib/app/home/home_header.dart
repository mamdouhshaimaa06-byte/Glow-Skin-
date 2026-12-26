import 'package:flutter/material.dart';
import 'package:glow_skin/shared/theme/app_colors.dart'; // 👈
import 'package:glow_skin/shared/widgets/app_logo.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.userName,
    this.hasNotifications = true,
    this.onBellTap,
    this.onAvatarTap,
  });

  final String userName;
  final bool hasNotifications;
  final VoidCallback? onBellTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final initial = userName.isEmpty
        ? '?'
        : userName.characters.first.toUpperCase();

    return Row(
      children: [
        const AppLogo(fontSize: 24),
        const Spacer(),
        _CircleButton(
          onTap: onBellTap,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  size: 24,
                  color: AppColors.brandPurple, // 👈
                ),
                if (hasNotifications)
                  PositionedDirectional(
                    end: 13,
                    top: 12,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: AppColors.brandPink, // 👈
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        _CircleButton(
          onTap: onAvatarTap,
          child: Text(
            initial,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.brandPurple, // 👈
            ),
          ),
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.homeGlass, // 👈
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.homeGlassBorder), // 👈
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 48, height: 48, child: Center(child: child)),
      ),
    );
  }
}
