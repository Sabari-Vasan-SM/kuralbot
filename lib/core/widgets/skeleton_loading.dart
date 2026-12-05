import 'package:flutter/material.dart';

class _SkeletonPulseScope extends InheritedNotifier<AnimationController> {
  const _SkeletonPulseScope({
    required AnimationController controller,
    required super.child,
  }) : super(notifier: controller);

  static AnimationController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_SkeletonPulseScope>()
        ?.notifier;
  }
}

/// Provides a single shared pulse [AnimationController] for descendant
/// [SkeletonBox] widgets, avoiding per-box ticker overhead.
class SkeletonPulse extends StatefulWidget {
  const SkeletonPulse({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SkeletonPulseScope(
      controller: _controller,
      child: widget.child,
    );
  }
}

/// Smooth pulsing placeholder block matching the Stitch surface palette.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 10,
  });

  final double? width;
  final double height;
  final double borderRadius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  AnimationController? _localController;

  @override
  void dispose() {
    _localController?.dispose();
    super.dispose();
  }

  AnimationController _resolveController(BuildContext context) {
    final shared = _SkeletonPulseScope.maybeOf(context);
    if (shared != null) return shared;
    return _localController ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final baseColor = colorScheme.surfaceContainer;
    final highlightColor = colorScheme.surfaceContainerHigh;
    final controller = _resolveController(context);

    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(controller.value);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(baseColor, highlightColor, t),
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}

/// Skeleton for the Featured Daily Kural card on Home.
class DailyKuralSkeleton extends StatelessWidget {
  const DailyKuralSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SkeletonPulse(
      child: Container(
        padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SkeletonBox(width: 36, height: 36, borderRadius: 18),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(width: 110, height: 14, borderRadius: 7),
                    SizedBox(height: 6),
                    SkeletonBox(width: 72, height: 11, borderRadius: 6),
                  ],
                ),
              ),
              const SkeletonBox(width: 68, height: 26, borderRadius: 9999),
            ],
          ),
          const SizedBox(height: 20),
          const SkeletonBox(width: double.infinity, height: 22, borderRadius: 8),
          const SizedBox(height: 10),
          const SkeletonBox(width: 220, height: 22, borderRadius: 8),
          const SizedBox(height: 18),
          const SkeletonBox(width: double.infinity, height: 14, borderRadius: 7),
          const SizedBox(height: 8),
          const SkeletonBox(width: 240, height: 14, borderRadius: 7),
          const SizedBox(height: 18),
          Divider(height: 1, color: colorScheme.outlineVariant),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 96, height: 20, borderRadius: 10),
              SkeletonBox(width: 124, height: 36, borderRadius: 9999),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

/// Skeleton for the 3 section cards on Home or Explore.
class SectionsListSkeleton extends StatelessWidget {
  const SectionsListSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: List.generate(count, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == count - 1 ? 0 : 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: colorScheme.outlineVariant),
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(width: 140, height: 18, borderRadius: 8),
                      SizedBox(height: 8),
                      SkeletonBox(width: 110, height: 13, borderRadius: 6),
                    ],
                  ),
                ),
                SkeletonBox(width: 24, height: 24, borderRadius: 12),
              ],
            ),
          ),
        );
      }),
    );
  }
}

/// Skeleton for grouped two-line chapter rows on Explore.
class ChaptersListSkeleton extends StatelessWidget {
  const ChaptersListSkeleton({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: List.generate(count, (index) {
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 170, height: 17, borderRadius: 8),
                          SizedBox(height: 8),
                          SkeletonBox(width: 130, height: 13, borderRadius: 6),
                        ],
                      ),
                    ),
                    SkeletonBox(width: 20, height: 20, borderRadius: 10),
                  ],
                ),
              ),
              if (index < count - 1)
                Divider(height: 1, color: colorScheme.outlineVariant),
            ],
          );
        }),
      ),
    );
  }
}

/// Skeleton for grouped Kural rows inside Chapter drill-down.
class KuralsGroupSkeleton extends StatelessWidget {
  const KuralsGroupSkeleton({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: List.generate(count, (index) {
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonBox(width: 64, height: 14, borderRadius: 7),
                          SizedBox(height: 10),
                          SkeletonBox(
                            width: double.infinity,
                            height: 16,
                            borderRadius: 7,
                          ),
                          SizedBox(height: 6),
                          SkeletonBox(width: 200, height: 16, borderRadius: 7),
                        ],
                      ),
                    ),
                    SizedBox(width: 12),
                    SkeletonBox(width: 20, height: 20, borderRadius: 10),
                  ],
                ),
              ),
              if (index < count - 1)
                Divider(height: 1, color: colorScheme.outlineVariant),
            ],
          );
        }),
      ),
    );
  }
}

/// Skeleton list of standalone Kural cards (used in Search).
class KuralCardsListSkeleton extends StatelessWidget {
  const KuralCardsListSkeleton({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 120),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: count,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, _) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkeletonBox(width: 66, height: 24, borderRadius: 9999),
                SizedBox(width: 10),
                SkeletonBox(width: 120, height: 14, borderRadius: 7),
              ],
            ),
            SizedBox(height: 14),
            SkeletonBox(width: double.infinity, height: 18, borderRadius: 8),
            SizedBox(height: 8),
            SkeletonBox(width: 210, height: 18, borderRadius: 8),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for Kural Detail screen body.
class KuralDetailSkeleton extends StatelessWidget {
  const KuralDetailSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 180, height: 14, borderRadius: 7),
              SizedBox(height: 18),
              SkeletonBox(width: double.infinity, height: 22, borderRadius: 8),
              SizedBox(height: 10),
              SkeletonBox(width: 230, height: 22, borderRadius: 8),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SkeletonBox(width: 120, height: 18, borderRadius: 8),
        const SizedBox(height: 12),
        const Row(
          children: [
            SkeletonBox(width: 104, height: 36, borderRadius: 9999),
            SizedBox(width: 8),
            SkeletonBox(width: 120, height: 36, borderRadius: 9999),
            SizedBox(width: 8),
            SkeletonBox(width: 84, height: 36, borderRadius: 9999),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: double.infinity, height: 15, borderRadius: 7),
              SizedBox(height: 8),
              SkeletonBox(width: double.infinity, height: 15, borderRadius: 7),
              SizedBox(height: 8),
              SkeletonBox(width: 190, height: 15, borderRadius: 7),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SkeletonBox(width: 148, height: 18, borderRadius: 8),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: double.infinity, height: 16, borderRadius: 7),
              SizedBox(height: 8),
              SkeletonBox(width: 220, height: 16, borderRadius: 7),
              SizedBox(height: 16),
              SkeletonBox(width: double.infinity, height: 14, borderRadius: 7),
              SizedBox(height: 8),
              SkeletonBox(width: 240, height: 14, borderRadius: 7),
            ],
          ),
        ),
      ],
    );
  }
}

/// Skeleton for the Random Kural modal bottom sheet.
class RandomKuralSheetSkeleton extends StatelessWidget {
  const RandomKuralSheetSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkeletonPulse(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 150, height: 14, borderRadius: 7),
            SizedBox(height: 14),
            SkeletonBox(width: double.infinity, height: 20, borderRadius: 8),
            SizedBox(height: 8),
            SkeletonBox(width: 210, height: 20, borderRadius: 8),
            SizedBox(height: 16),
            SkeletonBox(width: double.infinity, height: 14, borderRadius: 7),
            SizedBox(height: 8),
            SkeletonBox(width: 240, height: 14, borderRadius: 7),
          ],
        ),
      ),
    );
  }
}
