import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/auth/forgot_password_screen.dart';
import '../../screens/auth/reset_password_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/games/battleship/battleship_screen.dart';
import '../../screens/games/sudoku/sudoku_game_screen.dart';
import '../../screens/games/rubik/rubik_game_screen.dart';
import '../../screens/games/game2048/game2048_game_screen.dart';
import '../../screens/social/friends_screen.dart';
import '../../screens/social/chat_screen.dart';
import '../../screens/leaderboard/leaderboard_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/settings/settings_screen.dart'; // ✅ Added
import '../../screens/main_screen.dart';
import '../../screens/splash_screen.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static GoRouter router(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/splash',
      refreshListenable: authProvider, // ✅ Listen to AuthProvider changes!
      redirect: (context, state) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final isAuthenticated = authProvider.isAuthenticated;
        final location = state.matchedLocation;
        final isAuthRoute = location == '/login' || 
                           location == '/register' || 
                           location == '/forgot-password' || 
                           location.startsWith('/reset-password');
        
        // Only log once per unique state to avoid spam
        if (location != '/login' || isAuthenticated) {
          debugPrint('🔀 GoRouter redirect: isAuthenticated=$isAuthenticated, location=$location');
        }
        
        // Splash screen: redirect based on auth state
        if (location == '/splash') {
          if (isAuthenticated) {
            debugPrint('🔀 Redirecting from splash to /home (authenticated)');
            return '/home';
          } else {
            debugPrint('🔀 Redirecting from splash to /login (not authenticated)');
            return '/login';
          }
        }
        
        // Not authenticated: redirect to login (except auth routes)
        if (!isAuthenticated && !isAuthRoute) {
          return '/login';
        }
        
        // Authenticated: redirect from login to home
        if (isAuthenticated && (location == '/login' || location == '/register')) {
          debugPrint('🔀 Redirecting to /home (authenticated, was on auth page)');
          return '/home';
        }
        
        return null;
      },
      routes: [
        GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/reset-password',
      builder: (context, state) {
        final token = state.uri.queryParameters['token'] ?? '';
        return ResetPasswordScreen(token: token);
      },
    ),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => MainScreen(child: child),
          routes: [
            GoRoute(
              path: '/home',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: HomeScreen(),
              ),
            ),
            GoRoute(
              path: '/friends',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: FriendsScreen(),
              ),
            ),
            GoRoute(
              path: '/leaderboard',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: LeaderboardScreen(),
              ),
            ),
            GoRoute(
              path: '/profile',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ProfileScreen(),
              ),
            ),
          ],
        ),
        // Game routes (full screen)
        GoRoute(
          path: '/games/battleship',
          builder: (context, state) => const BattleshipScreen(),
        ),
        GoRoute(
          path: '/games/sudoku',
          builder: (context, state) => const SudokuGameScreen(),
        ),
        GoRoute(
          path: '/games/rubik',
          builder: (context, state) => const RubikGameScreen(),
        ),
        GoRoute(
          path: '/games/2048',
          builder: (context, state) => const Game2048GameScreen(),
        ),
        GoRoute(
          path: '/chat/:friendId',
          builder: (context, state) {
            final friendIdStr = state.pathParameters['friendId']!;
            final friendId = int.tryParse(friendIdStr) ?? 0;
            final friendName = state.uri.queryParameters['name'];
            return ChatScreen(
              friendId: friendId,
              friendName: friendName,
            );
          },
        ),
        // ✅ Settings screen
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    );
  }
}
