import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'app_shell.dart';
import '../../features/home/views/home_tab.dart';
import '../../features/songs/views/songs_tab.dart';
import '../../features/songs/views/song_detail_view.dart';
import '../../features/songs/views/song_editor_view.dart';
import '../../features/songs/views/text_song_editor_view.dart';
import '../../features/songs/views/solo_practice_view.dart';
import '../../features/services/views/services_tab.dart';
import '../../features/services/views/service_detail_view.dart';
import '../../features/connect/views/connect_tab.dart';
import '../../features/profile/views/profile_tab.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainNavigationShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/songs',
                builder: (context, state) => const SongsTab(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const TextSongEditorView(),
                  ),
                  GoRoute(
                    path: ':songId',
                    builder: (context, state) {
                      final songId = int.tryParse(state.pathParameters['songId'] ?? '');
                      if (songId == null) return const SongDetailView(songId: 0);
                      return SongDetailView(songId: songId);
                    },
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) {
                          final songId = int.tryParse(state.pathParameters['songId'] ?? '');
                          if (songId == null) return const SongEditorView(songId: null);
                          return SongEditorView(songId: songId);
                        },
                      ),
                      GoRoute(
                        path: 'practice',
                        builder: (context, state) {
                          final songId = int.tryParse(state.pathParameters['songId'] ?? '');
                          if (songId == null) return const SongDetailView(songId: 0);
                          return SoloPracticeView(songId: songId);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/services',
                builder: (context, state) => const ServicesTab(),
                routes: [
                  GoRoute(
                    path: ':serviceId',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) {
                      final serviceId = int.tryParse(state.pathParameters['serviceId'] ?? '');
                      if (serviceId == null) return const ServiceDetailView(serviceId: 0);
                      return ServiceDetailView(serviceId: serviceId);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/live',
                builder: (context, state) => const ConnectTab(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileTab(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
