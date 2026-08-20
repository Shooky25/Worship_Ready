import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AppRailItem extends StatelessWidget {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const AppRailItem({
    super.key,
    required this.icon,
    this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  }) : assert(label.length >= 2);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: SizedBox(
        width: 68,
        height: 44,
        child: Center(
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isActive ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isActive ? (activeIcon ?? icon) : icon,
                size: 19,
                color: isActive ? AppColors.accentOnFill : AppColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
