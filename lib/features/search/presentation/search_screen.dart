import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/kural_card.dart';
import '../../../core/widgets/skeleton_loading.dart';
import '../../../core/widgets/stitch_ui.dart';
import '../../bookmarks/providers/bookmarks_providers.dart';
import '../providers/search_providers.dart';

/// Search screen supporting Kural number lookup and Tamil/English keyword search.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _searchController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(searchProvider).query;
    _searchController = TextEditingController(text: initialQuery);
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(searchProvider.notifier).loadMore();
    }
  }

  void _clearSearch() {
    _searchController.clear();
    ref.read(searchProvider.notifier).onQueryChanged('');
    setState(() {});
  }

  void _applyQuickQuery(String query) {
    _searchController.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    final notifier = ref.read(searchProvider.notifier);
    notifier.onQueryChanged(query);
    notifier.search();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
                            'Search',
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
                            'Tamil words, English keywords, or Kural number',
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  padding: const EdgeInsets.only(left: 16, right: 6),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search,
                        size: 22,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          style: AppTheme.tamilBodyStyle(context),
                          onChanged: (value) {
                            ref
                                .read(searchProvider.notifier)
                                .onQueryChanged(value);
                            setState(() {});
                          },
                          onSubmitted: (_) =>
                              ref.read(searchProvider.notifier).search(),
                          decoration: InputDecoration(
                            hintText: 'குறளைத் தேடுங்கள்...',
                            hintStyle: AppTheme.tamilBodyStyle(
                              context,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      if (_searchController.text.isNotEmpty)
                        IconButton(
                          tooltip: 'Clear search',
                          onPressed: _clearSearch,
                          icon: Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: IconButton(
                          tooltip: 'Submit search',
                          onPressed: () =>
                              ref.read(searchProvider.notifier).search(),
                          icon: Icon(
                            Icons.arrow_forward,
                            size: 20,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: _buildBody(context, state),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SearchState state) {
    final trimmed = state.query.trim();

    if (trimmed.isEmpty) {
      return _InitialEmptyState(onQuickQuery: _applyQuickQuery);
    }

    if (state.isLoading && state.results.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: KuralCardsListSkeleton(),
      );
    }

    if (state.error != null && state.results.isEmpty) {
      return ErrorView(
        message: state.error!,
        onRetry: () => ref.read(searchProvider.notifier).search(),
      );
    }

    if (state.results.isEmpty) {
      return const _NoResultsView();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
          child: Text(
            '${state.total} Results',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            itemCount: state.results.length + (state.isLoadingMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index >= state.results.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final kural = state.results[index];
              final isBookmarked = ref.watch(
                isBookmarkedProvider(kural.number),
              );
              return KuralCard(
                number: kural.number,
                lines: kural.kural,
                sectionName: kural.section.ta,
                chapterName: kural.chapter.ta,
                subtitleMeaning: kural.meaning.en,
                isBookmarked: isBookmarked,
                onTap: () =>
                    context.push('/kural/${kural.number}', extra: kural),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _InitialEmptyState extends StatelessWidget {
  const _InitialEmptyState({required this.onQuickQuery});

  final ValueChanged<String> onQuickQuery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 120),
      child: Center(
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
                  Icons.manage_search,
                  size: 28,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'குறளைத் தேடுங்கள்',
                textAlign: TextAlign.center,
                style: AppTheme.tamilTitleStyle(context),
              ),
              const SizedBox(height: 8),
              Text(
                'Enter a Tamil word, an English concept like "love" or "learning", or a couplet number from 1 to 1330.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 22 / 14,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _QuickQueryChip(
                    label: 'அன்பு',
                    onPressed: () => onQuickQuery('அன்பு'),
                  ),
                  _QuickQueryChip(
                    label: 'கல்வி',
                    onPressed: () => onQuickQuery('கல்வி'),
                  ),
                  _QuickQueryChip(
                    label: 'குறள் 1',
                    onPressed: () => onQuickQuery('1'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickQueryChip extends StatelessWidget {
  const _QuickQueryChip({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ActionChip(
      label: Text(
        label,
        style: AppTheme.tamilLabelStyle(
          context,
          color: colorScheme.onSurface,
        ),
      ),
      backgroundColor: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      side: BorderSide(color: colorScheme.outlineVariant),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      onPressed: onPressed,
    );
  }
}

class _NoResultsView extends StatelessWidget {
  const _NoResultsView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 120),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainer,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.search_off,
                  size: 28,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No matching Kurals found',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Try another Tamil word, English keyword, or a number between 1 and 1330.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 22 / 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
