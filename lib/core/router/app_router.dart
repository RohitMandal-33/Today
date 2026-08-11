import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/journey/presentation/journey_screen.dart';
import '../../features/timeline/presentation/timeline_screen.dart';
import '../../features/today/presentation/morning_brief_screen.dart';
import '../../features/today/presentation/today_screen.dart';
import '../../features/you/presentation/you_screen.dart';
import '../widgets/app_shell.dart';
import 'routes.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.today,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.today,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: TodayScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'brief',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const MorningBriefScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.timeline,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: TimelineScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.journey,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: JourneyScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.you,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: YouScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
