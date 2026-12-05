import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/kural_card.dart';
import '../../../core/widgets/stitch_ui.dart';
import '../../../data/models/kural.dart';
import '../providers/bookmarks_providers.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarks = ref.watch(bookmarksProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subtitle = bookmarks.length == 1
        ? '1 bookmarked couplet'
        : '${bookmarks.length} bookmarked couplets';

    return Scaffold(
      body: DecoratedBox(
        decoration: AppTheme.mintWashDecoration(context),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saved Kurals',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 26,
                              height: 32 / 26,
                              letterSpacing: -0.3,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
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
              ),
              Expanded(
                child: bookmarks.isEmpty
                    ? const _EmptyBookmarksView()
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                        itemCount: bookmarks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final kural = bookmarks[index];
                          return _BookmarkItem(kural: kural);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookmarkItem extends ConsumerWidget {
  const _BookmarkItem({required this.kural});

  final Kural kural;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final sectionName = kural.section.ta.isNotEmpty
        ? kural.section.ta
        : kural.section.en;
    final chapterName = kural.chapter.ta.isNotEmpty
        ? kural.chapter.ta
        : kural.chapter.en;
    final meaningPreview = kural.meaning.en.isNotEmpty
        ? kural.meaning.en
        : kural.meaning.taMuVa;

    return Dismissible(
      key: ValueKey(kural.number),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: colorScheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) {
        ref.read(bookmarksProvider.notifier).remove(kural.number);
      },
      child: KuralCard(
        number: kural.number,
        lines: kural.kural,
        sectionName: sectionName,
        chapterName: chapterName,
        subtitleMeaning: meaningPreview,
        isBookmarked: true,
        onTap: () => context.push('/kural/${kural.number}', extra: kural),
        trailing: IconButton(
          tooltip: 'Remove bookmark',
          onPressed: () {
            ref.read(bookmarksProvider.notifier).remove(kural.number);
          },
          icon: Icon(
            Icons.bookmark,
            color: colorScheme.secondary,
          ),
        ),
      ),
    );
  }
}

class _EmptyBookmarksView extends StatelessWidget {
  const _EmptyBookmarksView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 120),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.bookmark_outline,
                  size: 28,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'சேமித்த குறள்கள் இல்லை',
                textAlign: TextAlign.center,
                style: AppTheme.tamilTitleStyle(context),
              ),
              const SizedBox(height: 8),
              Text(
                'Bookmark your favourite couplets while reading to revisit them anytime.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 22 / 14,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.go('/explore'),
                style: FilledButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Text('Explore Kurals'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
