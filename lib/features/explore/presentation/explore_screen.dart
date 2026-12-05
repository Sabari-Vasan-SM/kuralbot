import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/skeleton_loading.dart';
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
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          const ProfileHeaderButton(),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Divisions + Chapters / Kurals
              ...sectionsAsync.when(
                loading: () => [
                  const SliverPadding(
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [
                          SkeletonPulse(
                            child: SkeletonBox(
                              width: double.infinity,
                              height: 60,
                              borderRadius: 18,
                            ),
                          ),
                          SizedBox(height: 24),
                          ChaptersListSkeleton(),
                        ],
                      ),
                    ),
                  ),
                ],
                error: (error, _) => [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverToBoxAdapter(
                      child: ErrorView(
                        message: 'Failed to load sections.',
                        onRetry: () => ref.invalidate(sectionsProvider),
                      ),
                    ),
                  ),
                ],
                data: (sections) {
                  if (sections.isEmpty) {
                    return [
                      const SliverPadding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, 120),
                        sliver: SliverToBoxAdapter(
                          child: ErrorView(message: 'No sections available.'),
                        ),
                      ),
                    ];
                  }

                  final activeSection = sections.firstWhere(
                    (s) => s.id == _selectedSectionId,
                    orElse: () => sections.first,
                  );

                  return [
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _SlidingDivisionSelector(
                              sections: sections,
                              selectedSectionId: activeSection.id,
                              onSelected: (sectionId) {
                                setState(() {
                                  _selectedSectionId = sectionId;
                                  _selectedChapter = null;
                                });
                              },
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                    if (_selectedChapter == null)
                      ..._buildChaptersSlivers(
                        context,
                        ref,
                        activeSection,
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                        sliver: SliverToBoxAdapter(
                          child: _ChapterKuralsSection(
                            chapter: _selectedChapter!,
                            onBack: () {
                              setState(() {
                                _selectedChapter = null;
                              });
                            },
                          ),
                        ),
                      ),
                  ];
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildChaptersSlivers(
    BuildContext context,
    WidgetRef ref,
    Section section,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chaptersAsync = ref.watch(chaptersBySectionProvider(section.id));

    return chaptersAsync.when(
      loading: () => [
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 120),
          sliver: SliverToBoxAdapter(child: ChaptersListSkeleton()),
        ),
      ],
      error: (error, _) => [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
          sliver: SliverToBoxAdapter(
            child: ErrorView(
              message: 'Failed to load chapters.',
              onRetry: () =>
                  ref.invalidate(chaptersBySectionProvider(section.id)),
            ),
          ),
        ),
      ],
      data: (chapters) {
        if (chapters.isEmpty) {
          return [
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 120),
              sliver: SliverToBoxAdapter(
                child: ErrorView(message: 'No chapters found for this section.'),
              ),
            ),
          ];
        }

        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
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
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            sliver: SliverList.builder(
              itemCount: chapters.length,
              addAutomaticKeepAlives: false,
              itemBuilder: (context, index) {
                final chapter = chapters[index];
                final isFirst = index == 0;
                final isLast = index == chapters.length - 1;
                final borderRadius = (isFirst || isLast)
                    ? BorderRadius.vertical(
                        top: isFirst ? const Radius.circular(24) : Radius.zero,
                        bottom: isLast
                            ? const Radius.circular(24)
                            : Radius.zero,
                      )
                    : BorderRadius.zero;

                final row = _ChapterRow(
                  chapter: chapter,
                  onTap: () {
                    setState(() {
                      _selectedChapter = chapter;
                    });
                  },
                );

                return RepaintBoundary(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: borderRadius,
                      border: Border(
                        left: BorderSide(color: colorScheme.outlineVariant),
                        right: BorderSide(color: colorScheme.outlineVariant),
                        top: isFirst
                            ? BorderSide(color: colorScheme.outlineVariant)
                            : BorderSide.none,
                        bottom: BorderSide(color: colorScheme.outlineVariant),
                      ),
                    ),
                    child: (isFirst || isLast)
                        ? ClipRRect(
                            borderRadius: borderRadius,
                            child: row,
                          )
                        : row,
                  ),
                );
              },
            ),
          ),
        ];
      },
    );
  }
}

class _SlidingDivisionSelector extends StatelessWidget {
  const _SlidingDivisionSelector({
    required this.sections,
    required this.selectedSectionId,
    required this.onSelected,
  });

  final List<Section> sections;
  final int selectedSectionId;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedIndex = sections
        .indexWhere((s) => s.id == selectedSectionId)
        .clamp(0, sections.length - 1);
    final alignmentX = sections.length <= 1
        ? 0.0
        : -1.0 + (2.0 * selectedIndex / (sections.length - 1));
    const thumbColor = AppTheme.accentMint;

    return Container(
      height: 60,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment: Alignment(alignmentX, 0),
            child: FractionallySizedBox(
              widthFactor: 1 / sections.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: thumbColor,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: thumbColor.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: sections.map((section) {
              final isSelected = section.id == selectedSectionId;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: '${section.ta} ${section.en}',
                  child: InkWell(
                    onTap: () => onSelected(section.id),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            section.ta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppTheme.tamilLabelStyle(
                              context,
                              color: isSelected
                                  ? AppTheme.onAccentMint
                                  : colorScheme.onSurface,
                            ).copyWith(
                              fontSize: 12.5,
                              height: 1.25,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            section.en,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 11,
                              height: 1.15,
                              color: isSelected
                                  ? AppTheme.onAccentMint
                                      .withValues(alpha: 0.82)
                                  : colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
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
          loading: () => const KuralsGroupSkeleton(),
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
