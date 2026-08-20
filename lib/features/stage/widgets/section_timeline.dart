import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens/app_radius.dart';
import '../../../core/theme/tokens/app_typography.dart';
import '../../../core/utils/haptic_helper.dart';
import '../../songs/models/song_models.dart';

class SectionTimeline extends StatelessWidget {
  final List<SectionData> sections;
  final int activeSectionIndex;
  final String? sectionLoopId;
  final void Function(int index) onTapSection;

  const SectionTimeline({
    super.key,
    required this.sections,
    required this.activeSectionIndex,
    required this.sectionLoopId,
    required this.onTapSection,
  });

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: sections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final section = sections[index];
          final isActive = index == activeSectionIndex;
          final isLoop = sectionLoopId == section.id;
          final color = AppColors.sectionColor(section.name);
          final name = section.name.isNotEmpty ? section.name : 'Section ${index + 1}';

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticHelper.light();
              onTapSection(index);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              constraints: const BoxConstraints(minWidth: 72),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isActive
                    ? color.withValues(alpha: 0.18)
                    : AppColors.glassFill,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: isActive
                      ? color.withValues(alpha: 0.5)
                      : AppColors.glassBorder,
                  width: isActive ? 1.5 : 0.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name.toUpperCase(),
                    style: TextStyle(
                      color: isActive ? color : AppColors.textSecondary,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isLoop) ...[
                    const SizedBox(width: 6),
                    Icon(Icons.repeat, size: 12,
                        color: isActive ? color : AppColors.accent),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
