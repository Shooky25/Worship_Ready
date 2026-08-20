import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';


class AvatarMember {
  final String id;
  final String initials;

  const AvatarMember({required this.id, required this.initials});
}

class AvatarStack extends StatelessWidget {
  final List<AvatarMember> members;
  final int maxVisible;
  final double size;

  const AvatarStack({
    super.key,
    required this.members,
    this.maxVisible = 4,
    this.size = 22,
  });

  Color _colorFor(String id) {
    final hash = id.hashCode;
    final palette = AppColors.avatarPalette;
    return palette[hash.abs() % palette.length];
  }

  Color _textColor(Color bg) {
    if (bg == AppColors.avatarPalette[1] || bg == AppColors.avatarPalette[2]) {
      return const Color(0xFF000000);
    }
    return const Color(0xFFFFFFFF);
  }

  @override
  Widget build(BuildContext context) {
    final visible = members.take(maxVisible).toList();
    final overflow = members.length - maxVisible;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(visible.length, (i) {
          final member = visible[i];
          final bg = _colorFor(member.id);
          return Transform.translate(
            offset: Offset(-(size / 3 * i).roundToDouble(), 0),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.background, width: 2),
              ),
              child: Center(
                child: Text(
                  member.initials,
                  style: TextStyle(
                    color: _textColor(bg),
                    fontSize: size * 0.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
        if (overflow > 0)
          Transform.translate(
            offset: Offset(-(size / 3 * maxVisible).roundToDouble() + size / 3, 0),
            child: Container(
              width: size,
              height: size,
              decoration: const BoxDecoration(
                color: AppColors.divider,
                shape: BoxShape.circle,
                border: Border.fromBorderSide(BorderSide(color: AppColors.background, width: 2)),
              ),
              child: Center(
                child: Text(
                  '+$overflow',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: size * 0.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
