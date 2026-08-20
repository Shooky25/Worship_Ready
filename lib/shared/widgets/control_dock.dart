import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';


class DockAction {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  const DockAction({
    required this.icon,
    this.label,
    required this.onTap,
  });
}

class ControlDock extends StatelessWidget {
  final List<DockAction> secondaryLeft;
  final DockAction primary;
  final List<DockAction> secondaryRight;

  const ControlDock({
    super.key,
    required this.secondaryLeft,
    required this.primary,
    required this.secondaryRight,
  });

  @override
  Widget build(BuildContext context) {
    const double dockHeight = 56;
    return Container(
      height: dockHeight,
      decoration: BoxDecoration(
        color: AppColors.surface1,
        borderRadius: BorderRadius.circular(dockHeight / 2),
      ),
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          ...secondaryLeft.map(_buildSecondary),
          if (secondaryLeft.isNotEmpty) const SizedBox(width: 4),
          Expanded(child: _buildPrimary()),
          if (secondaryRight.isNotEmpty) const SizedBox(width: 4),
          ...secondaryRight.map(_buildSecondary),
        ],
      ),
    );
  }

  Widget _buildSecondary(DockAction action) {
    return GestureDetector(
      onTap: action.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
        ),
        child: Icon(action.icon, size: 15, color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildPrimary() {
    return GestureDetector(
      onTap: primary.onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (primary.label != null) ...[
              Icon(primary.icon, size: 16, color: AppColors.accentOnFill),
              const SizedBox(width: 6),
              Text(
                primary.label!,
                style: const TextStyle(
                  color: AppColors.accentOnFill,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ] else
              Icon(primary.icon, size: 16, color: AppColors.accentOnFill),
          ],
        ),
      ),
    );
  }
}
