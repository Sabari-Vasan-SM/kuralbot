import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_theme.dart';
import '../../data/models/kural.dart';
import '../../data/repositories/kural_repository.dart';
import 'skeleton_loading.dart';
import 'stitch_ui.dart';

/// Shows a Stitch-styled centered popup dialog displaying a random Kural.
Future<void> showRandomKuralSheet(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Random Kural',
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (dialogContext, _, _) {
      final colorScheme = Theme.of(dialogContext).colorScheme;
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: const _RandomKuralSheetContent(),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _RandomKuralSheetContent extends ConsumerStatefulWidget {
  const _RandomKuralSheetContent();

  @override
  ConsumerState<_RandomKuralSheetContent> createState() =>
      _RandomKuralSheetContentState();
}

class _RandomKuralSheetContentState
    extends ConsumerState<_RandomKuralSheetContent> {
  late Future<Kural> _kuralFuture;

  @override
  void initState() {
    super.initState();
    _kuralFuture = _fetchRandomKural();
  }

  Future<Kural> _fetchRandomKural() {
    return ref.read(kuralRepositoryProvider).getRandomKural();
  }

  void _shuffle() {
    setState(() {
      _kuralFuture = _fetchRandomKural();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
      child: FutureBuilder<Kural>(
        future: _kuralFuture,
        builder: (context, snapshot) {
          final kural = snapshot.data;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                    Text(
                      'Random Kural',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (kural != null) ...[
                      const SizedBox(width: 10),
                      KuralBadgePill(number: kural.number),
                    ],
                    const Spacer(),
                    CircleIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const RandomKuralSheetSkeleton()
                else if (snapshot.hasError)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 40,
                          color: colorScheme.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Unable to load a random Kural right now.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: _shuffle,
                          style: OutlinedButton.styleFrom(
                            shape: const StadiumBorder(),
                            minimumSize: const Size(140, 48),
                          ),
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                else if (kural != null) ...[
                  if (kural.chapter.ta.isNotEmpty ||
                      kural.section.ta.isNotEmpty) ...[
                    Text(
                      [
                        if (kural.section.ta.isNotEmpty) kural.section.ta,
                        if (kural.chapter.ta.isNotEmpty) kural.chapter.ta,
                      ].join(' • '),
                      style: AppTheme.tamilLabelStyle(
                        context,
                        color: colorScheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  for (var i = 0; i < kural.kural.length; i++) ...[
                    Text(
                      kural.kural[i],
                      style: AppTheme.tamilKuralStyle(context),
                    ),
                    if (i < kural.kural.length - 1) const SizedBox(height: 4),
                  ],
                  const SizedBox(height: 16),
                  if (_meaningText(kural).isNotEmpty)
                    Text(
                      _meaningText(kural),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 22 / 14,
                      ),
                    ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _shuffle,
                          style: OutlinedButton.styleFrom(
                            shape: const StadiumBorder(),
                            side: BorderSide(color: colorScheme.outlineVariant),
                            minimumSize: const Size.fromHeight(48),
                          ),
                          icon: const Icon(Icons.shuffle_rounded, size: 18),
                          label: const Text('Shuffle Again'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            final router = GoRouter.of(context);
                            Navigator.of(context).pop();
                            router.push('/kural/${kural.number}', extra: kural);
                          },
                          style: FilledButton.styleFrom(
                            shape: const StadiumBorder(),
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            minimumSize: const Size.fromHeight(48),
                          ),
                          child: const Text('Read Full Kural'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
    );
  }

  String _meaningText(Kural kural) {
    if (kural.meaning.enModern.trim().isNotEmpty) {
      return kural.meaning.enModern.trim();
    }
    return kural.meaning.en.trim();
  }
}
