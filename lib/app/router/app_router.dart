import 'package:app_ui/app_ui.dart';
import 'package:cantapp/home/home.dart';
import 'package:cantapp/import/import.dart';
import 'package:cantapp/received/received.dart';
import 'package:cantapp/search/search.dart';
import 'package:cantapp/setlist/setlist.dart';
import 'package:cantapp/setlists/setlists.dart';
import 'package:cantapp/settings/settings.dart';
import 'package:cantapp/song/song.dart';
import 'package:cantapp/song_editor/song_editor.dart';
import 'package:cantapp/songbook/songbook.dart';
import 'package:cantapp/songbooks/songbooks.dart';
import 'package:cantapp/songs/songs.dart';
import 'package:cantapp/source/source.dart';
import 'package:go_router/go_router.dart';
import 'package:import_repository/import_repository.dart';
import 'package:material_ui/material_ui.dart';

int _id(GoRouterState s, [String name = 'id']) =>
    int.parse(s.pathParameters[name]!);

/// Every place of the app and its address.
GoRouter createAppRouter() {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/songs',
    routes: [
      StatefulShellRoute(
        builder: (context, state, shell) => HomeShell(shell: shell),
        navigatorContainerBuilder: (context, shell, children) => BranchSwitcher(
          currentIndex: shell.currentIndex,
          children: children,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/songs', builder: (_, _) => const SongsPage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/books',
                builder: (_, _) => const SongbooksPage(),
                routes: [
                  // Above the tab bar: the index has its own controls there.
                  GoRoute(
                    parentNavigatorKey: rootKey,
                    path: ':id',
                    pageBuilder: (_, s) => BookPage(
                      key: s.pageKey,
                      opening: s.extra is BookOpening
                          ? s.extra! as BookOpening
                          : null,
                      child: SongbookPage(songbookId: _id(s)),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/setlists',
                builder: (_, _) => const SetlistsPage(),
                routes: [
                  // Above the tab bar: its own button takes that place.
                  GoRoute(
                    parentNavigatorKey: rootKey,
                    path: ':id',
                    builder: (_, s) => SetlistPage(setlistId: _id(s)),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      // Full-screen routes, above the navigation bar.
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/song/new',
        pageBuilder: (_, s) => MaterialPage(
          key: s.pageKey,
          fullscreenDialog: true,
          child: SongEditorPage(
            songbookId: int.tryParse(s.uri.queryParameters['book'] ?? ''),
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/received',
        // The file is not in the address: without it there is nothing to show.
        redirect: (_, s) => s.extra is ImportSource ? null : '/songs',
        pageBuilder: (_, s) => MaterialPage(
          key: s.pageKey,
          fullscreenDialog: true,
          child: ReceivedPage(source: s.extra! as ImportSource),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/song/:id',
        pageBuilder: (_, s) => LeafPage(
          key: s.pageKey,
          turn: s.extra is LeafTurn ? s.extra! as LeafTurn : null,
          child: SongPage(songId: _id(s)),
        ),
        routes: [
          GoRoute(
            parentNavigatorKey: rootKey,
            path: 'edit',
            builder: (_, s) => SongEditorPage(songId: _id(s)),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/search',
        pageBuilder: (_, s) => FadePage(
          key: s.pageKey,
          child: SearchPage(
            favoritesOnly: s.uri.queryParameters.containsKey('favorites'),
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/import',
        pageBuilder: (_, s) => MaterialPage(
          key: s.pageKey,
          fullscreenDialog: true,
          child: ImportPage(
            follow: s.uri.queryParameters.containsKey('follow'),
          ),
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/source/:id',
        builder: (_, s) => SourcePage(
          songbookId: _id(s),
          page: int.tryParse(s.uri.queryParameters['page'] ?? '') ?? 1,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootKey,
        path: '/play/:id',
        builder: (_, s) => SetlistPlayerPage(
          setlistId: _id(s),
          initialIndex: int.tryParse(s.uri.queryParameters['start'] ?? '') ?? 0,
        ),
      ),
    ],
  );
}
