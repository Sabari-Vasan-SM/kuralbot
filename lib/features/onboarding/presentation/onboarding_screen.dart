import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../profile/providers/profile_providers.dart';
import '../../settings/providers/settings_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  String _interestSection = 'aram';
  String _preferredCommentary = 'ta_mu_va';
  int _dailyGoal = 1;
  bool _dailyNotificationEnabled = true;
  String _reminderTime = '07:00';
  bool _isSubmitting = false;

  static const List<({String id, String label})> _interestOptions = [
    (id: 'aram', label: 'அறத்துப்பால் • Virtue'),
    (id: 'porul', label: 'பொருட்பால் • Wealth'),
    (id: 'inbam', label: 'காமத்துப்பால் • Love'),
  ];

  static const List<({String id, String label})> _commentaryOptions = [
    (id: 'ta_mu_va', label: 'மு. வரதராசனார்'),
    (id: 'ta_salamon', label: 'சாலமன் பாப்பையா'),
    (id: 'ta_kalaignar', label: 'கலைஞர்'),
  ];

  static const List<({int value, String label})> _goalOptions = [
    (value: 1, label: '1 Kural / day'),
    (value: 3, label: '3 Kurals / day'),
    (value: 5, label: '5 Kurals / day'),
  ];

  static const List<({String value, String label})> _timePresets = [
    (value: '07:00', label: '7:00 AM'),
    (value: '08:30', label: '8:30 AM'),
    (value: '20:00', label: '8:00 PM'),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);

    try {
      await ref.read(profileProvider.notifier).saveProfile(
            name: _nameController.text.trim(),
            interestSection: _interestSection,
            preferredCommentary: _preferredCommentary,
            dailyGoal: _dailyGoal,
          );

      final settingsNotifier = ref.read(settingsProvider.notifier);
      await settingsNotifier.setReminderTime(_reminderTime);
      await settingsNotifier.setDailyNotification(_dailyNotificationEnabled);
      await settingsNotifier.completeOnboarding();

      if (!mounted) return;
      context.go('/home');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Container(
        decoration: AppTheme.mintWashDecoration(context),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                    child: Text(
                      'வணக்கம் • Welcome',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Set up your KuralBot profile',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Saved locally on your device. You can update this anytime.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
                _OnboardingCard(
                  title: 'Your Name',
                  child: TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Your Name',
                      hintText: 'e.g. Kavitha',
                      filled: true,
                      fillColor: colorScheme.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 16),
                _OnboardingCard(
                  title: 'Primary Interest (பால்)',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _interestOptions.map((option) {
                      final selected = _interestSection == option.id;
                      return ChoiceChip(
                        label: Text(option.label),
                        selected: selected,
                        onSelected: (_) {
                          setState(() => _interestSection = option.id);
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                _OnboardingCard(
                  title: 'Preferred Tamil Commentary',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _commentaryOptions.map((option) {
                      final selected = _preferredCommentary == option.id;
                      return ChoiceChip(
                        label: Text(option.label),
                        selected: selected,
                        onSelected: (_) {
                          setState(() => _preferredCommentary = option.id);
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                _OnboardingCard(
                  title: 'Daily Reading Goal',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _goalOptions.map((option) {
                      final selected = _dailyGoal == option.value;
                      return ChoiceChip(
                        label: Text(option.label),
                        selected: selected,
                        onSelected: (_) {
                          setState(() => _dailyGoal = option.value);
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                _OnboardingCard(
                  title: 'Daily Kural Reminder',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Daily Push Notification'),
                        subtitle: const Text('Receive இன்றைய குறள் reminder'),
                        value: _dailyNotificationEnabled,
                        onChanged: (value) {
                          setState(() => _dailyNotificationEnabled = value);
                        },
                      ),
                      if (_dailyNotificationEnabled) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _timePresets.map((preset) {
                            final selected = _reminderTime == preset.value;
                            return ChoiceChip(
                              label: Text(preset.label),
                              selected: selected,
                              onSelected: (_) {
                                setState(() => _reminderTime = preset.value);
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9999),
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Start Exploring',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
