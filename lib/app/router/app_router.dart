import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralbot/app/theme/app_theme.dart';
import 'package:kuralbot/core/widgets/random_kural_sheet.dart';
import 'package:kuralbot/data/models/chapter.dart';
import 'package:kuralbot/data/models/kural.dart';
import 'package:kuralbot/features/bookmarks/presentation/bookmarks_screen.dart';
import 'package:kuralbot/features/explore/presentation/chapter_kurals_screen.dart';
import 'package:kuralbot/features/explore/presentation/explore_screen.dart';
import 'package:kuralbot/features/home/presentation/home_screen.dart';
import 'package:kuralbot/features/kural_detail/presentation/kural_detail_screen.dart';
import 'package:kuralbot/features/onboarding/presentation/onboarding_screen.dart';
import 'package:kuralbot/features/profile/presentation/profile_screen.dart';
import 'package:kuralbot/features/search/presentation/search_screen.dart';
import 'package:kuralbot/features/settings/presentation/settings_screen.dart';
import 'package:kuralbot/features/settings/providers/settings_providers.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  final hasCompletedOnboarding =
      ref.read(initialSettingsProvider).hasCompletedOnboarding;

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: hasCompletedOnboarding ? '/home' : '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return _AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/explore',
              builder: (context, state) {
                final sectionParam = state.uri.queryParameters['section'];
                final sectionId = int.tryParse(sectionParam ?? '') ?? 1;
                return ExploreScreen(
                  initialSectionId: sectionId.clamp(1, 3),
                );
              },
              routes: [
                GoRoute(
                  path: 'chapter/:id',
                  parentNavigatorKey: _rootNavigatorKey,
                  builder: (context, state) {
                    final chapterId =
                        int.tryParse(state.pathParameters['id'] ?? '') ?? 1;
                    final chapter =
                        state.extra is Chapter ? state.extra as Chapter : null;
                    return ChapterKuralsScreen(
                      chapterId: chapterId.clamp(1, 133),
                      chapter: chapter,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/bookmarks',
              builder: (context, state) => const BookmarksScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/kural/:number',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final number =
            int.tryParse(state.pathParameters['number'] ?? '') ?? 1;
        final initialKural =
            state.extra is Kural ? state.extra as Kural : null;
        return KuralDetailScreen(
          kuralNumber: number.clamp(1, 1330),
          initialKural: initialKural,
        );
      },
    ),
    GoRoute(
      path: '/profile',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/settings',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
  );
});

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<_DockDestination> _destinations = [
    _DockDestination(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    _DockDestination(
      label: 'Explore',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book,
    ),
    _DockDestination(
      label: 'Random Kural',
      icon: Icons.shuffle_rounded,
      selectedIcon: Icons.shuffle_rounded,
      isRandomAction: true,
    ),
    _DockDestination(
      label: 'Bookmarks',
      icon: Icons.bookmark_outline,
      selectedIcon: Icons.bookmark,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentIndex = navigationShell.currentIndex;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(9999),
                    border: Border.all(color: colorScheme.outlineVariant),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: List.generate(_destinations.length, (index) {
                      final dest = _destinations[index];
                      final isSelected =
                          !dest.isRandomAction && index == currentIndex;

                      return Expanded(
                        child: Semantics(
                          label: dest.label,
                          selected: isSelected,
                          button: true,
                          child: InkWell(
                            onTap: () {
                              if (dest.isRandomAction) {
                                showRandomKuralSheet(context);
                                return;
                              }
                              navigationShell.goBranch(
                                index,
                                initialLocation: index == currentIndex,
                              );
                            },
                            borderRadius: BorderRadius.circular(9999),
                            child: SizedBox(
                              height: 48,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isSelected ? dest.selectedIcon : dest.icon,
                                    size: 22,
                                    color: isSelected
                                        ? colorScheme.onSurface
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? AppTheme.accentMint
                                          : Colors.transparent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                label: 'Search',
                selected: currentIndex == 2,
                button: true,
                child: Material(
                  color: AppTheme.accentMint,
                  shape: const CircleBorder(),
                  elevation: 0,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => navigationShell.goBranch(
                      2,
                      initialLocation: currentIndex == 2,
                    ),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentMint.withValues(alpha: 0.35),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.search_rounded,
                        size: 24,
                        color: AppTheme.onAccentMint,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockDestination {
  const _DockDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.isRandomAction = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool isRandomAction;
}
