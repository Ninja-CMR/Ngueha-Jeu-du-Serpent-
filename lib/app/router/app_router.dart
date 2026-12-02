import 'package:go_router/go_router.dart';

import '../../features/classic/pages/classic_placeholder_page.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/profile/pages/profile_placeholder_page.dart';
import '../../features/story/pages/maquette_story_pages.dart';
import '../../features/story/pages/story_campaign_pages.dart';
import '../../features/settings/pages/settings_placeholder_page.dart';
import '../../features/story/pages/story_placeholder_page.dart';
import '../../game_world/rendering/game_world_preview_page.dart';

GoRouter createAppRouter({required int playerId, required String pseudo}) {
  return GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) =>
            HomePage(playerId: playerId, pseudo: pseudo),
      ),
      GoRoute(
        path: '/modes',
        builder: (context, state) => const GameModeSelectionPage(),
      ),
      GoRoute(
        path: '/classic',
        builder: (context, state) =>
            ClassicPlaceholderPage(playerId: playerId),
      ),
      GoRoute(
        path: '/story',
        builder: (context, state) => const StoryProloguePage(),
      ),
      GoRoute(
        path: '/story/map',
        builder: (context, state) => StoryMapPage(playerId: playerId),
      ),
      GoRoute(
        path: '/story/mission/:level',
        builder: (context, state) => StoryMissionDetailsPage(
          playerId: playerId,
          level: int.parse(state.pathParameters['level']!),
        ),
      ),
      GoRoute(
        path: '/story/game/:level',
        builder: (context, state) => StoryMissionPage(
          playerId: playerId,
          level: int.parse(state.pathParameters['level']!),
        ),
      ),
      GoRoute(
        path: '/story/complete/:level',
        builder: (context, state) => StoryLevelCompletePage(
          level: int.parse(state.pathParameters['level']!),
          score:
              int.tryParse(state.uri.queryParameters['score'] ?? '') ?? 0,
          foodCollected:
              int.tryParse(state.uri.queryParameters['foods'] ?? '') ?? 0,
          bonusApples:
              int.tryParse(state.uri.queryParameters['bonus'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/story/final',
        builder: (context, state) => const StoryFinalChapterPage(),
      ),
      GoRoute(
        path: '/story/epilogue',
        builder: (context, state) => const StoryEpiloguePage(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) =>
            ProfilePlaceholderPage(playerId: playerId, pseudo: pseudo),
      ),
      GoRoute(
        path: '/world-preview',
        builder: (context, state) => const GameWorldPreviewPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPlaceholderPage(),
      ),
    ],
  );
}
