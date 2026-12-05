import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/stitch_ui.dart';
import '../../../data/models/chapter.dart';
import '../../../data/models/kural.dart';
import '../../../data/models/section.dart';
import '../providers/explore_providers.dart';

/// Browse Thirukkural sections (பால்), chapters (அதிகாரம்), and inline Kurals.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({
    super.key,
    this.initialSectionId = 1,
  });

  final int initialSectionId;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late int _selectedSectionId;
  Chapter? _selectedChapter;

  @override
  void initState() {
    super.initState();
    _selectedSectionId = widget.initialSectionId;
  }

  @override
  void didUpdateWidget(covariant ExploreScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSectionId != oldWidget.initialSectionId &&
        widget.initialSectionId != _selectedSectionId) {
      setState(() {
        _selectedSectionId = widget.initialSectionId;
        _selectedChapter = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final sectionsAsync = ref.watch(sectionsProvider);

    return Scaffold(
      body: Container(
        decoration: AppTheme.mintWashDecoration(context),
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            children: [
              // Header
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Explore Kurals',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 26,
                            height: 32 / 26,
                            letterSpacing: -0.3,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Explore all 1,330 couplets',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const ThemeToggleButton(),
                ],
              ),
              const SizedBox(height: 24),

              // Divisions + Chapters / Kurals
              sectionsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: LoadingView(message: 'Loading sections...'),
                ),
                error: (error, _) => ErrorView(
                  message: 'Failed to load sections.',
                  onRetry: () => ref.invalidate(sectionsProvider),
                ),
                data: (sections) {
                  if (sections.isEmpty) {
                    return const ErrorView(message: 'No sections available.');
                  }

                  final activeSection = sections.firstWhere(
                    (s) => s.id == _selectedSectionId,
                    orElse: () => sections.first,
                  );

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 3 stacked division cards
                      for (var i = 0; i < sections.length; i++) ...[
                        _DivisionCard(
                          section: sections[i],
                          isActive: sections[i].id == activeSection.id,
                          onTap: () {
                            setState(() {
                              _selectedSectionId = sections[i].id;
                              _selectedChapter = null;
                            });
                          },
                        ),
                        if (i < sections.length - 1) const SizedBox(height: 12),
                      ],
                      const SizedBox(height: 24),

                      // Chapters list or inline 10-Kural drill-down
                      if (_selectedChapter == null)
                        _ChaptersSection(
                          section: activeSection,
                          onChapterTap: (chapter) {
                            setState(() {
                              _selectedChapter = chapter;
                            });
                          },
                        )
                      else
                        _ChapterKuralsSection(
                          chapter: _selectedChapter!,
                          onBack: () {
                            setState(() {
                              _selectedChapter = null;
                            });
                          },
                        ),
                    ],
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

class _DivisionCard extends StatelessWidget {
  const _DivisionCard({
    required this.section,
    required this.isActive,
    required this.onTap,
  });

  final Section section;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final kuralsCount = section.lastKural - section.firstKural + 1;
    final chaptersCount = (kuralsCount / 10).round();

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isActive ? colorScheme.primary : colorScheme.outlineVariant,
              width: isActive ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${section.ta} – ${section.en}',
                      style: AppTheme.tamilTitleStyle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$chaptersCount Chapters • $kuralsCount Kurals',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                Icons.arrow_forward_rounded,
                color: isActive
                    ? colorScheme.secondary
                    : colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChaptersSection extends ConsumerWidget {
  const _ChaptersSection({
    required this.section,
    required this.onChapterTap,
  });

  final Section section;
  final ValueChanged<Chapter> onChapterTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chaptersAsync = ref.watch(chaptersBySectionProvider(section.id));

    return chaptersAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: LoadingView(message: 'Loading chapters...'),
      ),
      error: (error, _) => ErrorView(
        message: 'Failed to load chapters.',
        onRetry: () => ref.invalidate(chaptersBySectionProvider(section.id)),
      ),
      data: (chapters) {
        if (chapters.isEmpty) {
          return const ErrorView(message: 'No chapters found for this section.');
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  section.ta.isNotEmpty ? section.ta : section.en,
                  style: AppTheme.tamilTitleStyle(context),
                ),
                Text(
                  '${chapters.length} Chapters',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < chapters.length; i++) ...[
                    _ChapterRow(
                      chapter: chapters[i],
                      onTap: () => onChapterTap(chapters[i]),
                    ),
                    if (i < chapters.length - 1)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: colorScheme.outlineVariant,
                      ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ChapterRow extends StatelessWidget {
  const _ChapterRow({
    required this.chapter,
    required this.onTap,
  });

  final Chapter chapter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${chapter.id}. ${chapter.ta}',
                      style: AppTheme.tamilTitleStyle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${chapter.en} • 10 Kurals',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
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

class _ChapterKuralsSection extends ConsumerWidget {
  const _ChapterKuralsSection({
    required this.chapter,
    required this.onBack,
  });

  final Chapter chapter;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final kuralsAsync = ref.watch(chapterKuralsProvider(chapter.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: onBack,
              style: TextButton.styleFrom(
                foregroundColor: colorScheme.secondary,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                minimumSize: const Size(0, 44),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.arrow_back_rounded,
                    size: 18,
                    color: colorScheme.secondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Chapters',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '10 Kurals',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${chapter.id}. ${chapter.ta}',
          style: AppTheme.tamilTitleStyle(context),
        ),
        const SizedBox(height: 12),
        kuralsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: LoadingView(message: 'Loading Kurals...'),
          ),
          error: (error, _) => ErrorView(
            message: 'Failed to load Kurals for this chapter.',
            onRetry: () => ref.invalidate(chapterKuralsProvider(chapter.id)),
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
                    _InlineKuralRow(kural: kurals[i]),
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
    );
  }
}

class _InlineKuralRow extends StatelessWidget {
  const _InlineKuralRow({required this.kural});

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
