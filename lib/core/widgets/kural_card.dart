import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import 'stitch_ui.dart';

/// Shared card displaying a Thirukkural couplet with metadata and optional meaning preview.
class KuralCard extends StatelessWidget {
  const KuralCard({
    super.key,
    required this.number,
    required this.lines,
    this.sectionName = '',
    required this.chapterName,
    this.subtitleMeaning,
    this.isBookmarked = false,
    this.onTap,
    this.trailing,
  });

  final int number;
  final List<String> lines;
  final String sectionName;
  final String chapterName;
  final String? subtitleMeaning;
  final bool isBookmarked;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final coupletStyle = AppTheme.tamilKuralSmStyle(context);

    return RepaintBoundary(
      child: Card(
        elevation: 0,
      color: colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  KuralBadgePill(number: number),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      chapterName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.tamilLabelStyle(
                        context,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ] else if (isBookmarked) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.bookmark_rounded,
                      size: 20,
                      color: colorScheme.secondary,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < lines.length && i < 2; i++) ...[
                Text(
                  lines[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: coupletStyle,
                ),
                if (i == 0 && lines.length > 1) const SizedBox(height: 2),
              ],
              if (subtitleMeaning != null &&
                  subtitleMeaning!.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  subtitleMeaning!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 22 / 14,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}
