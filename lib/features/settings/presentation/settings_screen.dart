import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/stitch_ui.dart';
import '../providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const List<_TimePreset> _presets = [
    _TimePreset(label: '7:00 AM', value: '07:00'),
    _TimePreset(label: '8:30 AM', value: '08:30'),
    _TimePreset(label: '8:00 PM', value: '20:00'),
  ];

  TimeOfDay _parseTime(String hhMm) {
    final parts = hhMm.split(':');
    final hour = parts.length == 2 ? int.tryParse(parts[0]) ?? 7 : 7;
    final minute = parts.length == 2 ? int.tryParse(parts[1]) ?? 0 : 0;
    return TimeOfDay(
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
    );
  }

  String _formatStorageTime(TimeOfDay time) {
    final hh = time.hour.toString().padLeft(2, '0');
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _formatDisplayTime(TimeOfDay time) {
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final mm = time.minute.toString().padLeft(2, '0');
    return '$hour12:$mm $period';
  }

  void _showReminderSnackBar(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    String currentHhMm,
  ) async {
    final initial = _parseTime(currentHhMm);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (pickerContext, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => Navigator.of(pickerContext).maybePop(),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: const SizedBox.expand(),
              ),
            ),
            if (child != null) Center(child: child),
          ],
        );
      },
    );
    if (picked != null) {
      await ref
          .read(settingsProvider.notifier)
          .setReminderTime(_formatStorageTime(picked));
      if (context.mounted) {
        _showReminderSnackBar(
          context,
          'Daily reminder scheduled for ${_formatDisplayTime(picked)}',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final parsedTime = _parseTime(settings.reminderTime);

    return Scaffold(
      body: Container(
        decoration: AppTheme.mintWashDecoration(context),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back,
                      tooltip: 'Back',
                      onPressed: () => context.pop(),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Settings',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                  children: [
                    Text(
                      'Appearance',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Theme',
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Choose light, dark, or system default',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.resolveWith(
                                (states) =>
                                    states.contains(WidgetState.selected)
                                        ? AppTheme.accentMint
                                        : colorScheme.surface,
                              ),
                              foregroundColor: WidgetStateProperty.resolveWith(
                                (states) =>
                                    states.contains(WidgetState.selected)
                                        ? AppTheme.onAccentMint
                                        : colorScheme.onSurface,
                              ),
                              side: WidgetStatePropertyAll(
                                BorderSide(color: colorScheme.outlineVariant),
                              ),
                            ),
                            segments: const [
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                icon: Icon(Icons.light_mode_outlined, size: 16),
                                label: Text('Light'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                icon: Icon(Icons.dark_mode_outlined, size: 16),
                                label: Text('Dark'),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.system,
                                icon: Icon(Icons.contrast, size: 16),
                                label: Text('System'),
                              ),
                            ],
                            selected: {settings.themeMode},
                            onSelectionChanged: (selection) {
                              if (selection.isNotEmpty) {
                                notifier.setThemeMode(selection.first);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Daily Kural Notification',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Daily Reminder',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Receive இன்றைய குறள் every day',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Switch(
                                  value: settings.dailyNotificationEnabled,
                                  activeThumbColor: AppTheme.onAccentMint,
                                  activeTrackColor: AppTheme.accentMint,
                                  onChanged: (enabled) async {
                                    await notifier
                                        .setDailyNotification(enabled);
                                    if (context.mounted) {
                                      _showReminderSnackBar(
                                        context,
                                        enabled
                                            ? 'Daily reminder scheduled for ${_formatDisplayTime(parsedTime)}'
                                            : 'Daily reminder turned off',
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: colorScheme.outlineVariant,
                          ),
                          AnimatedOpacity(
                            opacity:
                                settings.dailyNotificationEnabled ? 1.0 : 0.4,
                            duration: const Duration(milliseconds: 180),
                            child: IgnorePointer(
                              ignoring: !settings.dailyNotificationEnabled,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.schedule,
                                          size: 20,
                                          color: colorScheme.secondary,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Reminder Time',
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        const Spacer(),
                                        OutlinedButton(
                                          onPressed: () => _pickTime(
                                            context,
                                            ref,
                                            settings.reminderTime,
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            backgroundColor:
                                                colorScheme.surfaceContainer,
                                            side: BorderSide(
                                              color: colorScheme.outlineVariant,
                                            ),
                                            shape: const StadiumBorder(),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                          ),
                                          child: Text(
                                            _formatDisplayTime(parsedTime),
                                            style: theme.textTheme.labelLarge
                                                ?.copyWith(
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: _presets.map((preset) {
                                        final isSelected =
                                            settings.reminderTime ==
                                                preset.value;
                                        return ChoiceChip(
                                          label: Text(preset.label),
                                          selected: isSelected,
                                          showCheckmark: false,
                                          selectedColor: AppTheme.accentMint,
                                          labelStyle: theme.textTheme.labelLarge
                                              ?.copyWith(
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? AppTheme.onAccentMint
                                                : colorScheme.onSurface,
                                          ),
                                          onSelected: (_) async {
                                            await notifier.setReminderTime(
                                              preset.value,
                                            );
                                            if (context.mounted) {
                                              _showReminderSnackBar(
                                                context,
                                                'Daily reminder scheduled for ${preset.label}',
                                              );
                                            }
                                          },
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Developer Contact',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          _ContactRow(
                            icon: Icons.person_outline_rounded,
                            iconColor: colorScheme.secondary,
                            title: 'Developed by Sabarivasan',
                            subtitle: 'Flutter & Mobile Developer',
                          ),
                          Divider(
                            height: 1,
                            color: colorScheme.outlineVariant,
                          ),
                          _ContactRow(
                            icon: Icons.language_rounded,
                            iconColor: colorScheme.secondary,
                            title: 'Portfolio',
                            subtitle: 'https://portfolio.sabari.me/',
                            subtitleColor: colorScheme.secondary,
                            onTap: () => _openUrl(
                              context,
                              'https://portfolio.sabari.me/',
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: colorScheme.outlineVariant,
                          ),
                          _ContactRow(
                            icon: Icons.code_rounded,
                            iconColor: colorScheme.secondary,
                            title: 'GitHub',
                            subtitle: 'https://github.com/Sabari-Vasan-SM',
                            subtitleColor: colorScheme.secondary,
                            onTap: () => _openUrl(
                              context,
                              'https://github.com/Sabari-Vasan-SM',
                            ),
                          ),
                          Divider(
                            height: 1,
                            color: colorScheme.outlineVariant,
                          ),
                          _ContactRow(
                            icon: Icons.work_outline_rounded,
                            iconColor: colorScheme.secondary,
                            title: 'LinkedIn',
                            subtitle:
                                'https://www.linkedin.com/in/sabarivasan-sm/',
                            subtitleColor: colorScheme.secondary,
                            onTap: () => _openUrl(
                              context,
                              'https://www.linkedin.com/in/sabarivasan-sm/',
                            ),
                          ),
                        ],
                      ),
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
  Future<void> _openUrl(BuildContext context, String rawUrl) async {
    final uri = Uri.parse(rawUrl);
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      _showReminderSnackBar(context, 'Unable to open link');
    }
  }
}

class _TimePreset {
  const _TimePreset({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.subtitleColor,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color? subtitleColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: subtitleColor ?? colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.open_in_new_rounded,
                size: 18,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
