import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/random_kural_sheet.dart';
import '../../../core/widgets/stitch_ui.dart';
import '../../../data/models/kural.dart';
import '../../../data/models/section.dart';
import '../providers/home_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dailyAsync = ref.watch(dailyKuralProvider);
    final sectionsAsync = ref.watch(sectionsPreviewProvider);

    return Scaffold(
      body: Container(
        decoration: AppTheme.mintWashDecoration(context),
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(dailyKuralProvider);
              ref.invalidate(sectionsPreviewProvider);
              await Future.wait([
                ref.read(dailyKuralProvider.future),
                ref.read(sectionsPreviewProvider.future),
              ]);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
              children: [
                // Top Header Row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.menu_book_rounded,
                            size: 16,
                            color: colorScheme.onPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '1330',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const ThemeToggleButton(),
                    const SizedBox(width: 8),
                    CircleIconButton(
                      icon: Icons.person_outline_rounded,
                      tooltip: 'My Profile',
                      onPressed: () => context.push('/profile'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Brand Title Row
                Text(
                  'KuralBot',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 26,
                    height: 32 / 26,
                    letterSpacing: -0.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'திருக்குறள் • வாழ்வின் வழிகாட்டி',
                  style: AppTheme.tamilLabelStyle(
                    context,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),

                // Section 1 — Featured Daily Kural
                _DailyKuralSection(
                  dailyAsync: dailyAsync,
                  onRetry: () => ref.invalidate(dailyKuralProvider),
                ),
                const SizedBox(height: 24),

                // Section 2 — Explore Chapters
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'Explore Chapters',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/explore'),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.secondary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'All 133',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.secondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionsPreviewList(
                  sectionsAsync: sectionsAsync,
                  onRetry: () => ref.invalidate(sectionsPreviewProvider),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyKuralSection extends StatelessWidget {
  const _DailyKuralSection({
    required this.dailyAsync,
    required this.onRetry,
  });

  final AsyncValue<Kural> dailyAsync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final loadedKural = dailyAsync.asData?.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'இன்றைய குறள்',
              style: AppTheme.tamilLabelStyle(
                context,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (loadedKural != null)
              Text(
                '@குறள் ${loadedKural.number}',
                style: AppTheme.tamilLabelStyle(
                  context,
                  color: colorScheme.secondary,
                ).copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        dailyAsync.when(
          loading: () => Container(
            height: 220,
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: const LoadingView(message: 'Loading today\'s Kural...'),
          ),
          error: (error, _) => Container(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: ErrorView(
              message: 'Unable to load today\'s Kural.',
              onRetry: onRetry,
            ),
          ),
          data: (kural) => _DailyKuralCard(kural: kural),
        ),
      ],
    );
  }
}

class _DailyKuralCard extends StatelessWidget {
  const _DailyKuralCard({required this.kural});

  final Kural kural;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chapterNumber = (kural.chapter.id > 0 ? kural.chapter.id : 1)
        .toString()
        .padLeft(2, '0');
    final chapterTitle = kural.chapter.ta.isNotEmpty
        ? kural.chapter.ta
        : kural.chapter.en;
    final englishMeaning = kural.meaning.en.trim().isNotEmpty
        ? kural.meaning.en.trim()
        : kural.meaning.enModern.trim();

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  chapterNumber,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chapterTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.tamilLabelStyle(context),
                    ),
                    Text(
                      'Kural of the Day',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              KuralBadgePill(number: kural.number),
            ],
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < kural.kural.length; i++) ...[
            Text(
              kural.kural[i],
              style: AppTheme.tamilKuralStyle(context),
            ),
            if (i < kural.kural.length - 1) const SizedBox(height: 2),
          ],
          if (kural.meaning.taMuVa.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              kural.meaning.taMuVa.trim(),
              style: AppTheme.tamilBodyStyle(
                context,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (englishMeaning.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              englishMeaning,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 22 / 14,
              ),
            ),
          ],
          const SizedBox(height: 18),
          Divider(
            height: 1,
            thickness: 1,
            color: colorScheme.outlineVariant,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () =>
                    context.push('/kural/${kural.number}', extra: kural),
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.secondary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  minimumSize: const Size(0, 44),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Read More',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                      color: colorScheme.secondary,
                    ),
                  ],
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => showRandomKuralSheet(context),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.surfaceContainer,
                  foregroundColor: colorScheme.onSurface,
                  shape: const StadiumBorder(),
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                label: Text(
                  'Random Kural',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionsPreviewList extends StatelessWidget {
  const _SectionsPreviewList({
    required this.sectionsAsync,
    required this.onRetry,
  });

  final AsyncValue<List<Section>> sectionsAsync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return sectionsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: LoadingView(),
      ),
      error: (error, _) => Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: ErrorView(
          message: 'Unable to load sections.',
          onRetry: onRetry,
        ),
      ),
      data: (sections) {
        if (sections.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          children: [
            for (var i = 0; i < sections.length; i++) ...[
              _SectionCard(section: sections[i]),
              if (i < sections.length - 1) const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.section});

  final Section section;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chaptersCount =
        ((section.lastKural - section.firstKural + 1) / 10).round();

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go('/explore?section=${section.id}'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.ta.isNotEmpty ? section.ta : section.en,
                      style: AppTheme.tamilTitleStyle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${section.en} • $chaptersCount Chapters',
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
