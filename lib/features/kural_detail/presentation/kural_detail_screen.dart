import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/skeleton_loading.dart';
import '../../../core/widgets/stitch_ui.dart';
import '../../../data/models/kural.dart';
import '../../bookmarks/providers/bookmarks_providers.dart';
import '../../profile/providers/profile_providers.dart';
import '../providers/kural_detail_providers.dart';

enum _TamilCommentator {
  muVa('மு. வரதராசனார்'),
  salamon('சாலமன் பாப்பையா'),
  kalaignar('கலைஞர்');

  const _TamilCommentator(this.label);

  final String label;

  String textFor(Meaning meaning) {
    return switch (this) {
      _TamilCommentator.muVa => meaning.taMuVa,
      _TamilCommentator.salamon => meaning.taSalamon,
      _TamilCommentator.kalaignar => meaning.taKalaignar,
    };
  }
}

/// Displays a single Thirukkural couplet, Tamil/English meanings, share sheet, and prev/next dock.
class KuralDetailScreen extends ConsumerStatefulWidget {
  const KuralDetailScreen({
    super.key,
    required this.kuralNumber,
    this.initialKural,
  });

  final int kuralNumber;
  final Kural? initialKural;

  @override
  ConsumerState<KuralDetailScreen> createState() => _KuralDetailScreenState();
}

class _KuralDetailScreenState extends ConsumerState<KuralDetailScreen> {
  _TamilCommentator _selectedCommentator = _TamilCommentator.muVa;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(profileProvider.notifier).markKuralAsRead(widget.kuralNumber);
      }
    });
  }

  @override
  void didUpdateWidget(covariant KuralDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kuralNumber != widget.kuralNumber) {
      Future.microtask(() {
        if (mounted) {
          ref.read(profileProvider.notifier).markKuralAsRead(widget.kuralNumber);
        }
      });
    }
  }

  Kural? get _usableInitialKural {
    final initial = widget.initialKural;
    if (initial != null && initial.number == widget.kuralNumber) {
      return initial;
    }
    return null;
  }

  void _toggleBookmark(Kural kural, bool currentlyBookmarked) {
    ref.read(bookmarksProvider.notifier).toggle(kural);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            currentlyBookmarked
                ? 'Removed from bookmarks'
                : 'Saved to bookmarks',
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showShareSheet(BuildContext context, Kural kural) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final coupletText = kural.kural.take(2).join('\n');
    final shareText = [
      'குறள் ${kural.number}',
      coupletText,
      if (kural.meaning.en.trim().isNotEmpty) kural.meaning.en.trim(),
      'Shared via KuralBot',
    ].join('\n\n');

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Share Kural',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: Icon(
                        Icons.close,
                        size: 20,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'குறள் ${kural.number}',
                        style: AppTheme.tamilLabelStyle(
                          sheetContext,
                          color: colorScheme.secondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        coupletText,
                        style: AppTheme.tamilKuralSmStyle(sheetContext),
                      ),
                      if (kural.meaning.en.trim().isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          kural.meaning.en.trim(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 22 / 14,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        'Shared via KuralBot',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: shareText));
                    if (!sheetContext.mounted) return;
                    Navigator.of(sheetContext).pop();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text('Copied to clipboard'),
                          duration: Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    minimumSize: const Size(double.infinity, 48),
                    shape: const StadiumBorder(),
                    textStyle: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: const Icon(Icons.content_copy, size: 18),
                  label: const Text('Copy Text'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final initial = _usableInitialKural;
    final asyncKural = initial != null
        ? AsyncValue.data(initial)
        : ref.watch(kuralDetailProvider(widget.kuralNumber));

    final isBookmarked = ref.watch(isBookmarkedProvider(widget.kuralNumber));
    final loadedKural = asyncKural.asData?.value;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: AppTheme.mintWashDecoration(context),
        child: Stack(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CircleIconButton(
                          icon: Icons.arrow_back,
                          tooltip: 'Back',
                          onPressed: () => context.pop(),
                        ),
                        KuralBadgePill(number: widget.kuralNumber),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleIconButton(
                              icon: isBookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              iconColor: isBookmarked
                                  ? colorScheme.secondary
                                  : null,
                              tooltip: isBookmarked
                                  ? 'Remove bookmark'
                                  : 'Save bookmark',
                              onPressed: loadedKural == null
                                  ? null
                                  : () => _toggleBookmark(
                                      loadedKural,
                                      isBookmarked,
                                    ),
                            ),
                            const SizedBox(width: 8),
                            CircleIconButton(
                              icon: Icons.share_outlined,
                              tooltip: 'Share Kural',
                              onPressed: loadedKural == null
                                  ? null
                                  : () => _showShareSheet(context, loadedKural),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: asyncKural.when(
                      loading: () => const KuralDetailSkeleton(),
                      error: (error, _) {
                        final message = error is ApiException
                            ? error.message
                            : 'Unable to load Kural #${widget.kuralNumber}.';
                        return ErrorView(
                          message: message,
                          onRetry: () => ref.invalidate(
                            kuralDetailProvider(widget.kuralNumber),
                          ),
                        );
                      },
                      data: (kural) => _buildContent(context, kural),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 16,
              child: SafeArea(
                top: false,
                child: _PrevNextDock(kuralNumber: widget.kuralNumber),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Kural kural) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chapterLabel = kural.chapter.en.isNotEmpty
        ? '${kural.chapter.ta} • ${kural.chapter.en}'
        : kural.chapter.ta;
    final tamilMeaningText = _selectedCommentator.textFor(kural.meaning).trim();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chapterLabel,
                  style: AppTheme.tamilLabelStyle(
                    context,
                    color: colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 16),
                SelectableText(
                  kural.kural.take(2).join('\n'),
                  style: AppTheme.tamilKuralStyle(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Tamil Meaning',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final commentator in _TamilCommentator.values)
                _CommentatorTab(
                  label: commentator.label,
                  selected: _selectedCommentator == commentator,
                  onTap: () {
                    setState(() {
                      _selectedCommentator = commentator;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: SelectableText(
              tamilMeaningText.isEmpty
                  ? 'Not available for this Kural.'
                  : tamilMeaningText,
              style: AppTheme.tamilBodyStyle(
                context,
                color: tamilMeaningText.isEmpty
                    ? colorScheme.onSurfaceVariant
                    : colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'English Translation',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  kural.meaning.en.trim().isEmpty
                      ? 'Not available for this Kural.'
                      : kural.meaning.en.trim(),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 26 / 16,
                    color: kural.meaning.en.trim().isEmpty
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurface,
                  ),
                ),
                if (kural.meaning.enModern.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Divider(height: 1, color: colorScheme.outlineVariant),
                  const SizedBox(height: 12),
                  Text(
                    'Explanation',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    kural.meaning.enModern.trim(),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 22 / 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentatorTab extends StatelessWidget {
  const _CommentatorTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colorScheme.primary : colorScheme.surface,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9999),
            border: selected
                ? null
                : Border.all(color: colorScheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTheme.tamilLabelStyle(
                  context,
                  color: selected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrevNextDock extends StatelessWidget {
  const _PrevNextDock({required this.kuralNumber});

  final int kuralNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasPrev = kuralNumber > 1;
    final hasNext = kuralNumber < 1330;

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14111315),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.transparent,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: hasPrev
                    ? () => context.pushReplacement('/kural/${kuralNumber - 1}')
                    : null,
                customBorder: const StadiumBorder(),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chevron_left,
                        size: 18,
                        color: hasPrev
                            ? colorScheme.onSurface
                            : colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.4,
                              ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Previous Kural',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: hasPrev
                                ? colorScheme.onSurface
                                : colorScheme.onSurfaceVariant.withValues(
                                    alpha: 0.4,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Material(
              color: hasNext
                  ? AppTheme.accentMint
                  : AppTheme.accentMint.withValues(alpha: 0.4),
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: hasNext
                    ? () => context.pushReplacement('/kural/${kuralNumber + 1}')
                    : null,
                customBorder: const StadiumBorder(),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Next Kural',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: hasNext
                                ? AppTheme.onAccentMint
                                : AppTheme.onAccentMint.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: hasNext
                            ? AppTheme.onAccentMint
                            : AppTheme.onAccentMint.withValues(alpha: 0.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
