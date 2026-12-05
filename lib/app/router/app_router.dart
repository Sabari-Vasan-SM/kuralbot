import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralbot/app/theme/app_theme.dart';
import 'package:kuralbot/core/widgets/random_kural_sheet.dart';
import 'package:kuralbot/core/widgets/variable_blur.dart';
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
import 'package:kuralbot/features/splash/presentation/splash_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

CustomTransitionPage<void> _smoothPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _smoothPage(
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _smoothPage(
          state: state,
          child: const OnboardingScreen(),
        ),
      ),
      StatefulShellRoute(
        navigatorContainerBuilder: (context, navigationShell, children) {
          return _AnimatedBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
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
                    pageBuilder: (context, state) {
                      final chapterId =
                          int.tryParse(state.pathParameters['id'] ?? '') ?? 1;
                      final chapter = state.extra is Chapter
                          ? state.extra as Chapter
                          : null;
                      return _smoothPage(
                        state: state,
                        child: ChapterKuralsScreen(
                          chapterId: chapterId.clamp(1, 133),
                          chapter: chapter,
                        ),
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
        pageBuilder: (context, state) {
          final number =
              int.tryParse(state.pathParameters['number'] ?? '') ?? 1;
          final initialKural =
              state.extra is Kural ? state.extra as Kural : null;
          return _smoothPage(
            state: state,
            child: KuralDetailScreen(
              kuralNumber: number.clamp(1, 1330),
              initialKural: initialKural,
            ),
          );
        },
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _smoothPage(
          state: state,
          child: const ProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => _smoothPage(
          state: state,
          child: const SettingsScreen(),
        ),
      ),
    ],
  );
});

class _AnimatedBranchContainer extends StatelessWidget {
  const _AnimatedBranchContainer({
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: List.generate(children.length, (index) {
        final isCurrent = index == currentIndex;
        return IgnorePointer(
          ignoring: !isCurrent,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            opacity: isCurrent ? 1.0 : 0.0,
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              offset: isCurrent ? Offset.zero : const Offset(0, 0.015),
              child: TickerMode(
                enabled: isCurrent,
                child: children[index],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  static const Duration _animDuration = Duration(milliseconds: 350);
  static const Curve _animCurve = Curves.easeInOutCubic;
  static const double _scrollThreshold = 18.0;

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

  bool _isCompact = false;
  double _scrollAccumulator = 0.0;

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0.0;
      if (delta.abs() < 0.5) return false;

      // Always expand when scrolled back to the very top.
      if (notification.metrics.pixels <= 12.0) {
        _scrollAccumulator = 0.0;
        if (_isCompact) {
          setState(() => _isCompact = false);
        }
        return false;
      }

      // Reset accumulator when scroll direction reverses.
      if ((delta > 0 && _scrollAccumulator < 0) ||
          (delta < 0 && _scrollAccumulator > 0)) {
        _scrollAccumulator = 0.0;
      }

      _scrollAccumulator += delta;

      if (_scrollAccumulator >= _scrollThreshold && !_isCompact) {
        _scrollAccumulator = 0.0;
        setState(() => _isCompact = true);
      } else if (_scrollAccumulator <= -_scrollThreshold && _isCompact) {
        _scrollAccumulator = 0.0;
        setState(() => _isCompact = false);
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentIndex = widget.navigationShell.currentIndex;

    return Scaffold(
      extendBody: true,
      body: NotificationListener<ScrollNotification>(
        onNotification: _handleScrollNotification,
        child: widget.navigationShell,
      ),
      bottomNavigationBar: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: MediaQuery.paddingOf(context).bottom + 64,
            child: VariableBlur(
              direction: VariableBlurDirection.up,
              maximumBlurRadius: 16,
              blurMaximumRadiusInset: 0.4,
              dimmingTintColor: Theme.of(context).scaffoldBackgroundColor,
              dimmingAlpha: 0.85,
              dimmingFullColorInset: 0.4,
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth;
              final expandedDockWidth = (maxWidth - 68).clamp(200.0, 420.0);
              final compactDockWidth = (maxWidth * 0.62).clamp(196.0, 248.0);
              final dockWidth =
                  _isCompact ? compactDockWidth : expandedDockWidth;
              final dockHeight = _isCompact ? 48.0 : 60.0;

              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedContainer(
                    duration: _animDuration,
                    curve: _animCurve,
                    width: dockWidth,
                    height: dockHeight,
                    padding: EdgeInsets.symmetric(
                      horizontal: _isCompact ? 8 : 12,
                      vertical: _isCompact ? 4 : 6,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(color: colorScheme.outlineVariant),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: _isCompact ? 0.10 : 0.08,
                          ),
                          blurRadius: _isCompact ? 18 : 24,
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
                                if (_isCompact) {
                                  setState(() => _isCompact = false);
                                }
                                widget.navigationShell.goBranch(
                                  index,
                                  initialLocation: index == currentIndex,
                                );
                              },
                              borderRadius: BorderRadius.circular(9999),
                              child: SizedBox(
                                height: _isCompact ? 40 : 48,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      isSelected
                                          ? dest.selectedIcon
                                          : dest.icon,
                                      size: _isCompact ? 20 : 22,
                                      color: isSelected
                                          ? colorScheme.onSurface
                                          : colorScheme.onSurfaceVariant,
                                    ),
                                    SizedBox(height: _isCompact ? 3 : 4),
                                    AnimatedContainer(
                                      duration: _animDuration,
                                      curve: _animCurve,
                                      width: _isCompact ? 5 : 6,
                                      height: _isCompact ? 5 : 6,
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
                  AnimatedContainer(
                    duration: _animDuration,
                    curve: _animCurve,
                    width: _isCompact ? 0 : 68,
                    height: 56,
                    child: ClipRect(
                      child: OverflowBox(
                        maxWidth: 68,
                        minWidth: 68,
                        maxHeight: 56,
                        minHeight: 56,
                        alignment: Alignment.centerRight,
                        child: IgnorePointer(
                          ignoring: _isCompact,
                          child: AnimatedOpacity(
                            duration: _animDuration,
                            curve: _animCurve,
                            opacity: _isCompact ? 0.0 : 1.0,
                            child: AnimatedScale(
                              duration: _animDuration,
                              curve: _animCurve,
                              scale: _isCompact ? 0.75 : 1.0,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: Semantics(
                                  label: 'Search',
                                  selected: currentIndex == 2,
                                  button: true,
                                  child: Material(
                                    color: AppTheme.accentMint,
                                    shape: const CircleBorder(),
                                    elevation: 0,
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () => widget.navigationShell.goBranch(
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
                                              color: AppTheme.accentMint
                                                  .withValues(alpha: 0.35),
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
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        ),
      ],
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
