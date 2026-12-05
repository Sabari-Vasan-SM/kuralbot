import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/stitch_ui.dart';
import '../../bookmarks/providers/bookmarks_providers.dart';
import '../providers/profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const List<_InterestOption> _interests = [
    _InterestOption(
      key: 'aram',
      chipLabel: 'Virtue',
    ),
    _InterestOption(
      key: 'porul',
      chipLabel: 'Wealth',
    ),
    _InterestOption(
      key: 'inbam',
      chipLabel: 'Love',
    ),
  ];

  static const List<_CommentaryOption> _commentaries = [
    _CommentaryOption(key: 'ta_mu_va', label: 'மு. வரதராசனார்'),
    _CommentaryOption(key: 'ta_salamon', label: 'சாலமன் பாப்பையா'),
    _CommentaryOption(key: 'ta_kalaignar', label: 'கலைஞர் கருணாநிதி'),
  ];

  static const List<int> _dailyGoals = [1, 3, 5];

  Future<void> _showEditProfileSheet(
    BuildContext context,
    WidgetRef ref,
    ProfileState profile,
  ) {
    return showBlurredBottomSheet<void>(
      context: context,
      barrierLabel: 'Edit Profile',
      builder: (sheetContext) => _EditProfileSheet(
        initialName: profile.name,
        initialCommentary: profile.preferredCommentary,
        initialDailyGoal: profile.dailyGoal,
        commentaries: _commentaries,
        dailyGoals: _dailyGoals,
        onSave: ({
          required String name,
          required String preferredCommentary,
          required int dailyGoal,
        }) async {
          await ref.read(profileProvider.notifier).saveProfile(
                name: name,
                interestSection: ref.read(profileProvider).interestSection,
                preferredCommentary: preferredCommentary,
                dailyGoal: dailyGoal,
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final profile = ref.watch(profileProvider);
    final bookmarks = ref.watch(bookmarksProvider);

    final aramRead = profile.readKuralNumbers
        .where((n) => n >= 1 && n <= 380)
        .length;
    final porulRead = profile.readKuralNumbers
        .where((n) => n >= 381 && n <= 1080)
        .length;
    final inbamRead = profile.readKuralNumbers
        .where((n) => n >= 1081 && n <= 1330)
        .length;

    return Scaffold(
      body: Container(
        decoration: AppTheme.mintWashDecoration(context),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back,
                      tooltip: 'Back',
                      onPressed: () => context.pop(),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'My Profile',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    CircleIconButton(
                      icon: Icons.edit_outlined,
                      tooltip: 'Edit Profile',
                      onPressed: () =>
                          _showEditProfileSheet(context, ref, profile),
                    ),
                    const SizedBox(width: 8),
                    const ThemeToggleButton(),
                    const SizedBox(width: 8),
                    CircleIconButton(
                      icon: Icons.settings_outlined,
                      tooltip: 'Settings',
                      onPressed: () => context.push('/settings'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                  children: [
                    _IdentityHeaderCard(
                      name: profile.name,
                      subtitle: profile.nickname,
                      savedCount: bookmarks.length,
                      readCount: profile.readCount,
                      streakCount: profile.streakCount,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Kural Interest',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Tap to switch',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _SlidingInterestSelector(
                      options: _interests,
                      selectedKey: profile.interestSection,
                      onSelected: (key) {
                        ref
                            .read(profileProvider.notifier)
                            .setInterestSection(key);
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Reading Progress',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${profile.readCount} / 1,330',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.secondary,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ReadingProgressCard(
                      aramSaved: aramRead,
                      porulSaved: porulRead,
                      inbamSaved: inbamRead,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Reader Details',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _ReaderDetailsCard(
                      commentaryLabel: profile.commentaryLabel,
                      favouriteSection: profile.interestLabel,
                      dailyGoal: profile.dailyGoal,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InterestOption {
  const _InterestOption({
    required this.key,
    required this.chipLabel,
  });

  final String key;
  final String chipLabel;
}

class _CommentaryOption {
  const _CommentaryOption({
    required this.key,
    required this.label,
  });

  final String key;
  final String label;
}

class _IdentityHeaderCard extends StatelessWidget {
  const _IdentityHeaderCard({
    required this.name,
    required this.subtitle,
    required this.savedCount,
    required this.readCount,
    required this.streakCount,
  });

  final String name;
  final String subtitle;
  final int savedCount;
  final int readCount;
  final int streakCount;

  String _avatarText(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return 'தி';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      final first = String.fromCharCode(parts[0].runes.first).toUpperCase();
      final second = String.fromCharCode(parts[1].runes.first).toUpperCase();
      return '$first$second';
    }
    return String.fromCharCode(parts[0].runes.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayName = name.trim().isNotEmpty ? name.trim() : 'KuralBot Reader';
    final avatarText = _avatarText(name);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.primaryContainer,
              border: Border.all(
                color: colorScheme.outlineVariant,
                width: 1.5,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              avatarText,
              style: AppTheme.tamilKuralStyle(
                context,
                color: colorScheme.onPrimaryContainer,
              ).copyWith(
                fontSize: avatarText.length > 1 ? 28 : 34,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            displayName,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTheme.tamilLabelStyle(
              context,
              color: colorScheme.secondary,
            ),
          ),
          const SizedBox(height: 18),
          Divider(height: 1, color: colorScheme.outlineVariant),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _StatColumn(
                    value: '$savedCount',
                    label: 'Saved',
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colorScheme.outlineVariant,
                ),
                Expanded(
                  child: _StatColumn(
                    value: '$readCount',
                    label: 'Read',
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: colorScheme.outlineVariant,
                ),
                Expanded(
                  child: _StatColumn(
                    value: '${streakCount}d',
                    label: 'Streak',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SlidingInterestSelector extends StatelessWidget {
  const _SlidingInterestSelector({
    required this.options,
    required this.selectedKey,
    required this.onSelected,
  });

  final List<_InterestOption> options;
  final String selectedKey;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selectedIndex = options
        .indexWhere((o) => o.key == selectedKey)
        .clamp(0, options.length - 1);
    final alignmentX =
        options.length <= 1 ? 0.0 : -1.0 + (2.0 * selectedIndex / (options.length - 1));
    const thumbColor = AppTheme.accentMint;

    return Container(
      height: 52,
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
              widthFactor: 1 / options.length,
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
            children: options.map((option) {
              final isSelected = option.key == selectedKey;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: option.chipLabel,
                  child: InkWell(
                    onTap: () => onSelected(option.key),
                    borderRadius: BorderRadius.circular(14),
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: (theme.textTheme.labelLarge ?? const TextStyle())
                            .copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? AppTheme.onAccentMint
                              : colorScheme.onSurface,
                        ),
                        child: Text(option.chipLabel),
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

class _InterestChip extends StatelessWidget {
  const _InterestChip({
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
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: AppTheme.tamilLabelStyle(
              context,
              color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadingProgressCard extends StatelessWidget {
  const _ReadingProgressCard({
    required this.aramSaved,
    required this.porulSaved,
    required this.inbamSaved,
  });

  final int aramSaved;
  final int porulSaved;
  final int inbamSaved;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          _SectionProgressRow(
            label: 'அறத்துப்பால் • Virtue',
            count: aramSaved,
            total: 380,
          ),
          const SizedBox(height: 16),
          _SectionProgressRow(
            label: 'பொருட்பால் • Wealth',
            count: porulSaved,
            total: 700,
          ),
          const SizedBox(height: 16),
          _SectionProgressRow(
            label: 'காமத்துப்பால் • Love',
            count: inbamSaved,
            total: 250,
          ),
        ],
      ),
    );
  }
}

class _SectionProgressRow extends StatelessWidget {
  const _SectionProgressRow({
    required this.label,
    required this.count,
    required this.total,
  });

  final String label;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final progress = (count / total).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppTheme.tamilLabelStyle(context),
            ),
            Text(
              '$count / $total',
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(9999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: colorScheme.surfaceContainer,
            valueColor: const AlwaysStoppedAnimation<Color>(
              AppTheme.accentMint,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReaderDetailsCard extends StatelessWidget {
  const _ReaderDetailsCard({
    required this.commentaryLabel,
    required this.favouriteSection,
    required this.dailyGoal,
  });

  final String commentaryLabel;
  final String favouriteSection;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _DetailRow(
            label: 'Preferred Commentary',
            value: Text(
              commentaryLabel,
              style: AppTheme.tamilLabelStyle(context),
            ),
          ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          _DetailRow(
            label: 'Favourite Section',
            value: Text(
              favouriteSection,
              style: AppTheme.tamilLabelStyle(context),
            ),
          ),
          Divider(height: 1, color: colorScheme.outlineVariant),
          _DetailRow(
            label: 'Daily Goal',
            value: Text(
              '$dailyGoal ${dailyGoal == 1 ? 'Kural' : 'Kurals'} / day',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.secondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(child: value),
        ],
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({
    required this.initialName,
    required this.initialCommentary,
    required this.initialDailyGoal,
    required this.commentaries,
    required this.dailyGoals,
    required this.onSave,
  });

  final String initialName;
  final String initialCommentary;
  final int initialDailyGoal;
  final List<_CommentaryOption> commentaries;
  final List<int> dailyGoals;
  final Future<void> Function({
    required String name,
    required String preferredCommentary,
    required int dailyGoal,
  }) onSave;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late String _selectedCommentary;
  late int _selectedDailyGoal;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedCommentary = widget.initialCommentary;
    _selectedDailyGoal = widget.initialDailyGoal;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(
        name: _nameController.text.trim(),
        preferredCommentary: _selectedCommentary,
        dailyGoal: _selectedDailyGoal,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      padding: EdgeInsets.fromLTRB(24, 14, 24, 24 + bottomInset),
      child: SingleChildScrollView(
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
            const SizedBox(height: 18),
            Text(
              'Edit Profile',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Reader Name',
                hintText: 'KuralBot Reader',
                filled: true,
                fillColor: colorScheme.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Preferred Commentary',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.commentaries.map((option) {
                final isSelected = option.key == _selectedCommentary;
                return _InterestChip(
                  label: option.label,
                  selected: isSelected,
                  onTap: () => setState(() => _selectedCommentary = option.key),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text(
              'Daily Goal',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.dailyGoals.map((goal) {
                final isSelected = goal == _selectedDailyGoal;
                final label = '$goal ${goal == 1 ? 'Kural' : 'Kurals'} / day';
                return _InterestChip(
                  label: label,
                  selected: isSelected,
                  onTap: () => setState(() => _selectedDailyGoal = goal),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _handleSave,
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.accentMint,
                foregroundColor: AppTheme.onAccentMint,
                minimumSize: const Size.fromHeight(52),
                shape: const StadiumBorder(),
              ),
              child: Text(
                _saving ? 'Saving...' : 'Save Changes',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.onAccentMint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
