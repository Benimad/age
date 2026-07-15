import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartage/screens/main_shell.dart';
import 'package:smartage/screens/splash_screen.dart';
import 'package:smartage/screens/home_screen.dart';
import 'package:smartage/screens/age_calculator_screen.dart';
import 'package:smartage/screens/birthday_countdown_screen.dart';
import 'package:smartage/screens/date_difference_screen.dart';
import 'package:smartage/screens/family_profiles_screen.dart';
import 'package:smartage/screens/history_screen.dart';
import 'package:smartage/screens/favorites_screen.dart';
import 'package:smartage/screens/settings_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShell(navigationShell: navigationShell);
      },
      branches: [
        // Home Tab
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        // Calculator Tab
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/age-calculator',
              builder: (context, state) => const AgeCalculatorScreen(),
            ),
          ],
        ),
        // Countdown Tab
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/birthday-countdown',
              builder: (context, state) => const BirthdayCountdownScreen(),
            ),
          ],
        ),
        // Family Tab
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/family-profiles',
              builder: (context, state) => const FamilyProfilesScreen(),
            ),
          ],
        ),
        // Settings Tab
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    // Additional routes (not in bottom nav)
    GoRoute(
      path: '/date-difference',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const DateDifferenceScreen(),
    ),
    GoRoute(
      path: '/history',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const HistoryScreen(),
    ),
    GoRoute(
      path: '/favorites',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const FavoritesScreen(),
    ),
  ],
);