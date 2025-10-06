import 'package:go_router/go_router.dart';
import '../screens/splash_screen.dart';
import '../screens/home_screen.dart';
import '../screens/game_screen.dart';
import '../screens/room_screen.dart';
import '../screens/achievements_screen.dart';
import '../screens/leaderboard_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/tournament_screen.dart';
import '../screens/tournament_lobby_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/game/:mode',
        builder: (context, state) {
          final mode = state.pathParameters['mode'] ?? 'quick';
          final playerName = state.uri.queryParameters['player'] ?? 'Player';
          final difficulty = state.uri.queryParameters['difficulty'] ?? 'easy';
          return GameScreen(
            mode: mode,
            playerName: playerName,
            difficulty: difficulty,
          );
        },
      ),
      GoRoute(
        path: '/room/:roomId',
        builder: (context, state) {
          final roomId = state.pathParameters['roomId'] ?? '';
          final playerName = state.uri.queryParameters['player'] ?? 'Player';
          final isHost = state.uri.queryParameters['host'] == 'true';
          return RoomScreen(
            roomId: roomId,
            playerName: playerName,
            isHost: isHost,
          );
        },
      ),
      GoRoute(
        path: '/achievements',
        builder: (context, state) => const AchievementsScreen(),
      ),
      GoRoute(
        path: '/leaderboard',
        builder: (context, state) => const LeaderboardScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/tournament',
        builder: (context, state) => const TournamentScreen(),
      ),
      GoRoute(
        path: '/tournament/lobby',
        builder: (context, state) {
          final tournamentId = state.uri.queryParameters['id'] ?? '';
          final isHost = state.uri.queryParameters['host'] == 'true';
          return TournamentLobbyScreen(
            tournamentId: tournamentId,
            isHost: isHost,
          );
        },
      ),
    ],
  );
}
