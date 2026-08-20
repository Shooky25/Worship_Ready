import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../sync/providers/sync_provider.dart';

class CongregationDisplay extends ConsumerWidget {
  const CongregationDisplay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(syncProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Center(
          child: state.hasSections
              ? Text(
                  state.activeLine?.lyrics ?? '',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 64,
                    height: 1.4,
                    fontWeight: FontWeight.w300,
                  ),
                  textAlign: TextAlign.center,
                )
              : const Text(
                  'No song loaded',
                  style: TextStyle(color: AppTheme.textTertiary, fontSize: 32),
                ),
        ),
      ),
    );
  }
}
