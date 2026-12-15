import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/model/anime.dart';
import '../common/invalid_route_screen.dart';
import '../detail/detail_screen.dart';
import '../discover/discover_screen.dart';
import '../entry/entry_screen.dart';
import '../list/list_screen.dart';
import '../settings/settings_screen.dart';
import 'app_shell.dart';
import 'tab_branch_container.dart';

/// Navigator for routes drawn above the bottom bar (detail and entry form).
final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

/// Route paths in one place so screens never build path strings by hand.
abstract final class AppRoutes {
  static const String discover = '/discover';
  static const String list = '/list';
  static const String settings = '/settings';

  static String anime(int id) => '/anime/$id';

  static String entry(int animeId) => '/entry/$animeId';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.discover,
    routes: [
      StatefulShellRoute(
        builder: (context, state, shell) => AppShell(shell: shell),
        navigatorContainerBuilder: (context, shell, children) =>
            TabBranchContainer(
          currentIndex: shell.currentIndex,
          children: children,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.discover,
                builder: (context, state) => const DiscoverScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.list,
                builder: (context, state) => const ListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/anime/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null) return const InvalidRouteScreen();
          // `extra` is the tapped anime, when there is one.
          final preview = state.extra is Anime ? state.extra as Anime : null;
          return DetailScreen(animeId: id, preview: preview);
        },
      ),
      GoRoute(
        path: '/entry/:animeId',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['animeId'] ?? '');
          if (id == null) return const InvalidRouteScreen();
          return EntryScreen(animeId: id);
        },
      ),
    ],
  );
});
