import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'catalog_screen.dart';
import 'my_bookings_screen.dart';
import 'profile_screen.dart';

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  ConsumerState<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  DateTime? _lastBackPressTime;
  final Set<String> _mountedTabs = {'home'};

  @override
  Widget build(BuildContext context) {
    // Keep the user on the Profile tab when logging in/out shifts the tab indices
    ref.listen<bool>(isLoggedInProvider, (wasLoggedIn, nowLoggedIn) {
      if (wasLoggedIn == null || wasLoggedIn == nowLoggedIn) return;
      final currentTab = ref.read(navigationProvider);
      if (!wasLoggedIn && nowLoggedIn && currentTab == 2) {
        ref.read(navigationProvider.notifier).setTab(3);
      } else if (wasLoggedIn && !nowLoggedIn && currentTab >= 2) {
        ref.read(navigationProvider.notifier).setTab(2);
      }
    });

    final isLoggedIn = ref.watch(isLoggedInProvider);
    final currentIndex = ref.watch(navigationProvider);

    final tabIds = [
      'home',
      'catalog',
      if (isLoggedIn) 'bookings',
      'profile',
    ];
    final clampedIndex = currentIndex.clamp(0, tabIds.length - 1);
    _mountedTabs.add(tabIds[clampedIndex]);

    final screens = [
      const HomeScreen(key: ValueKey('home_tab')),
      _mountedTabs.contains('catalog')
          ? const CatalogScreen(key: ValueKey('catalog_tab'))
          : const SizedBox.shrink(key: ValueKey('catalog_placeholder')),
      if (isLoggedIn)
        _mountedTabs.contains('bookings')
            ? const MyBookingsScreen(key: ValueKey('bookings_tab'))
            : const SizedBox.shrink(key: ValueKey('bookings_placeholder')),
      _mountedTabs.contains('profile')
          ? const ProfileScreen(key: ValueKey('profile_tab'))
          : const SizedBox.shrink(key: ValueKey('profile_placeholder')),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        // 1. Try to pop tab history first (e.g. Profile -> Services -> Home)
        final handledByTabHistory =
            ref.read(navigationProvider.notifier).handleBackPress();
        if (handledByTabHistory) return;

        // 2. If on home tab, require double back tap within 2 seconds to exit app
        final now = DateTime.now();
        if (_lastBackPressTime == null ||
            now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
          _lastBackPressTime = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Press back again to exit',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }

        // 3. User pressed back twice quickly -> gracefully exit
        SystemNavigator.pop();
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(index: clampedIndex, children: screens),
        bottomNavigationBar: _buildFloatingBottomNav(
          context,
          ref,
          clampedIndex,
          isLoggedIn,
        ),
      ),
    );
  }

  Widget _buildFloatingBottomNav(
    BuildContext context,
    WidgetRef ref,
    int currentIndex,
    bool isLoggedIn,
  ) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1.0,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? 6 : 14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withValues(alpha: 0.12),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: AppTheme.border.withValues(alpha: 0.8),
                        width: 1.0,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildNavItem(
                          ref: ref,
                          index: 0,
                          currentIndex: currentIndex,
                          outlineIcon: Icons.home_outlined,
                          solidIcon: Icons.home_rounded,
                          label: 'Home',
                        ),
                        _buildNavItem(
                          ref: ref,
                          index: 1,
                          currentIndex: currentIndex,
                          outlineIcon: Icons.spa_outlined,
                          solidIcon: Icons.spa_rounded,
                          label: 'Services',
                        ),
                        if (isLoggedIn)
                          _buildNavItem(
                            ref: ref,
                            index: 2,
                            currentIndex: currentIndex,
                            outlineIcon: Icons.calendar_today_outlined,
                            solidIcon: Icons.calendar_month_rounded,
                            label: 'Bookings',
                          ),
                        _buildNavItem(
                          ref: ref,
                          index: isLoggedIn ? 3 : 2,
                          currentIndex: currentIndex,
                          outlineIcon: Icons.person_outline_rounded,
                          solidIcon: Icons.person_rounded,
                          label: 'Profile',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required WidgetRef ref,
    required int index,
    required int currentIndex,
    required IconData outlineIcon,
    required IconData solidIcon,
    required String label,
  }) {
    final isSelected = currentIndex == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => ref.read(navigationProvider.notifier).setTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.primary.withValues(alpha: 0.08)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  isSelected ? solidIcon : outlineIcon,
                  size: 22,
                  color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? AppTheme.primary : AppTheme.textMuted,
                  letterSpacing: isSelected ? -0.1 : 0,
                ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
