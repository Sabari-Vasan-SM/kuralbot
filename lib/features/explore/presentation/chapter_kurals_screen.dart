import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/stitch_ui.dart';
import '../../../data/models/chapter.dart';
import '../../../data/models/kural.dart';
import '../providers/explore_providers.dart';

/// Displays all 10 Kurals belonging to a specific chapter (அதிகாரம்).
class ChapterKuralsScreen extends ConsumerWidget {
  const ChapterKuralsScreen({
    super.key,
    required this.chapterId,
    this.chapter,
  });

  final int chapterId;
  final Chapter? chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final kuralsAsync = ref.watch(chapterKuralsProvider(chapterId));

    final titleText = (chapter != null && chapter!.ta.isNotEmpty)
        ? '${chapter!.id}. ${chapter!.ta}'
        : 'Chapter $chapterId';
    final subtitleText =
        (chapter != null && chapter!.en.isNotEmpty) ? chapter!.en : null;

    return Scaffold(
      body: Container(
        decoration: AppTheme.mintWashDecoration(context),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              // Top Header Row
              Row(
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onPressed: () => context.pop(),
                  ),
                  const Spacer(),
                  if (chapter != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Text(
                        '${chapter!.firstKural}–${chapter!.lastKural}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const ThemeToggleButton(),
                ],
              ),
              const SizedBox(height: 18),

              // Chapter Title
              Text(
                titleText,
                style: AppTheme.tamilTitleStyle(context).copyWith(
                  fontSize: 22,
                  height: 30 / 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitleText != null) ...[
                const SizedBox(height: 4),
                Text(
                  '$subtitleText • 10 Kurals',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // Grouped Kurals Card
              kuralsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: LoadingView(message: 'Loading Kurals...'),
                ),
                error: (error, _) => ErrorView(
                  message: 'Failed to load Kurals for this chapter.',
                  onRetry: () =>
                      ref.invalidate(chapterKuralsProvider(chapterId)),
                ),
                data: (kurals) {
                  if (kurals.isEmpty) {
                    return const ErrorView(
                      message: 'No Kurals found in this chapter.',
                    );
                  }

                  return Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < kurals.length; i++) ...[
                          _ChapterKuralRow(kural: kurals[i]),
                          if (i < kurals.length - 1)
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: colorScheme.outlineVariant,
                            ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChapterKuralRow extends StatelessWidget {
  const _ChapterKuralRow({required this.kural});

  final Kural kural;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push('/kural/${kural.number}', extra: kural),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'குறள் ${kural.number}',
                      style: AppTheme.tamilLabelStyle(
                        context,
                        color: colorScheme.secondary,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      kural.kural.join('\n'),
                      style: AppTheme.tamilBodyStyle(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
