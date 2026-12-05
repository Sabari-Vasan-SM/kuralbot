import 'dart:ui';

import 'package:flutter/material.dart';

/// Direction in which [VariableBlur] progresses from clear to blurred.
enum VariableBlurDirection {
  /// Maximum blur at the top edge, fading to clear toward the bottom.
  down,

  /// Maximum blur at the bottom edge, fading to clear toward the top.
  up,
}

/// A progressive (variable) blur + independent dimming gradient widget inspired
/// by TimOliver/BlurUIKit's `VariableBlurView`.
///
/// Unlike a uniform `BackdropFilter`, this progressively compounds blur from
/// `0` at the clear edge to [maximumBlurRadius] at the blurred edge, avoiding
/// hard horizontal seams over scrolling content.
class VariableBlur extends StatelessWidget {
  const VariableBlur({
    super.key,
    required this.direction,
    this.maximumBlurRadius = 16.0,
    this.blurMaximumRadiusInset = 0.35,
    this.dimmingTintColor,
    this.dimmingAlpha = 0.72,
    this.dimmingFullColorInset = 0.35,
    this.steps = 2,
  });

  final VariableBlurDirection direction;
  final double maximumBlurRadius;

  /// Relative fraction (0.0–1.0) from the maximum-blur edge where full blur
  /// begins; defaults to `0.35`.
  final double blurMaximumRadiusInset;

  /// Optional tint color for the independent dimming gradient.
  final Color? dimmingTintColor;

  /// Overall opacity (0.0–1.0) of [dimmingTintColor] at full color.
  final double dimmingAlpha;

  /// Relative fraction (0.0–1.0) from the maximum-blur edge where full dimming
  /// color is reached.
  final double dimmingFullColorInset;

  /// Number of progressive blur bands used to approximate a continuous
  /// variable blur without shader-layer artifacts.
  final int steps;

  @override
  Widget build(BuildContext context) {
    final tint = dimmingTintColor ?? Theme.of(context).scaffoldBackgroundColor;
    final clampedInset = blurMaximumRadiusInset.clamp(0.0, 0.85);
    final clampedDimInset = dimmingFullColorInset.clamp(0.0, 0.95);
    final clampedAlpha = dimmingAlpha.clamp(0.0, 1.0);
    final bandCount = steps.clamp(1, 6);

    // Distribute per-band sigma so compounding bands reach ~maximumBlurRadius
    // at the outer edge while starting gently near the clear edge.
    final baseSigma = maximumBlurRadius / (bandCount * 0.75);

    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final totalHeight = constraints.maxHeight;
          if (!totalHeight.isFinite || totalHeight <= 0) {
            return const SizedBox.shrink();
          }

          final isDown = direction == VariableBlurDirection.down;

          return Stack(
            fit: StackFit.expand,
            children: [
              // Progressive blur bands: widest (lightest) first, narrowest
              // (strongest) at the outer edge so blur compounds smoothly.
              for (int i = 0; i < bandCount; i++)
                _buildBlurBand(
                  index: i,
                  bandCount: bandCount,
                  totalHeight: totalHeight,
                  inset: clampedInset,
                  baseSigma: baseSigma,
                  isDown: isDown,
                ),

              // Independent dimming gradient (mirrors BlurUIKit's dimming
              // gradient layer).
              if (clampedAlpha > 0)
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: isDown
                          ? Alignment.topCenter
                          : Alignment.bottomCenter,
                      end: isDown
                          ? Alignment.bottomCenter
                          : Alignment.topCenter,
                      colors: [
                        tint.withValues(alpha: clampedAlpha),
                        tint.withValues(alpha: clampedAlpha * 0.65),
                        tint.withValues(alpha: 0.0),
                      ],
                      stops: [
                        0.0,
                        clampedDimInset.clamp(0.05, 0.9),
                        1.0,
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBlurBand({
    required int index,
    required int bandCount,
    required double totalHeight,
    required double inset,
    required double baseSigma,
    required bool isDown,
  }) {
    // Fraction of totalHeight covered by this band from the outer edge.
    // Band 0 covers 100%, last band covers `max(inset, 1 / bandCount)`.
    final minFraction = inset > 0 ? inset : (1.0 / bandCount);
    final t = bandCount <= 1 ? 1.0 : index / (bandCount - 1);
    final fraction = 1.0 - t * (1.0 - minFraction);
    final bandHeight = totalHeight * fraction;

    // Gentle quadratic ramp for sigma so the transition from crisp -> blurred
    // has no visible step.
    final sigma = baseSigma * (0.45 + 0.75 * t);

    return Positioned(
      top: isDown ? 0 : null,
      bottom: isDown ? null : 0,
      left: 0,
      right: 0,
      height: bandHeight,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
