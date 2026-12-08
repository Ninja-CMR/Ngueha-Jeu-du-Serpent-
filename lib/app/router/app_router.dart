import 'package:go_router/go_router.dart';

import '../../features/classic/pages/classic_game_page.dart';
import '../../features/home/pages/home_page.dart';
import '../../features/modes/pages/mode_selection_page.dart';
import '../../features/profile/pages/profile_placeholder_page.dart';
import '../../features/settings/pages/settings_placeholder_page.dart';
import '../../features/story/pages/story_placeholder_page.dart';
import '../../game_world/rendering/game_world_preview_page.dart';
import '../../snake_management/presentation/snake_preview_page.dart';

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
        path: '/classic',
        builder: (context, state) => const ClassicGamePage(),
      ),
      GoRoute(
        path: '/story',
        builder: (context, state) => const StoryPlaceholderPage(),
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
        path: '/snake',
        builder: (context, state) => const SnakePreviewPage(),
      ),
      GoRoute(
        path: '/snake-preview',
        builder: (context, state) => const SnakePreviewPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPlaceholderPage(),
      ),
      GoRoute(
        path: '/modes',
        builder: (context, state) => const ModeSelectionPage(),
      ),
    ],
  );
}
