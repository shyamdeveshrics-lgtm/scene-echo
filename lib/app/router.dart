import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/authentication/presentation/splash_screen.dart';
import '../features/authentication/presentation/welcome_auth_screen.dart';
import '../features/calendar/presentation/calendar_screen.dart';
import '../features/characters/presentation/character_explorer_screen.dart';
import '../features/characters/presentation/character_profile_screen.dart';
import '../features/daily_quote/presentation/quote_details_screen.dart';
import '../features/daily_quote/presentation/share_card_screen.dart';
import '../features/explore/presentation/explore_screen.dart';
import '../features/favorites/presentation/favorites_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/movies/presentation/movie_details_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/search/presentation/search_screen.dart';
import 'providers.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(appSessionProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final loc = state.matchedLocation;

      if (session.status == AuthStatus.initializing) {
        return loc == '/splash' ? null : '/splash';
      }
      if (session.status == AuthStatus.unauthenticated) {
        return loc == '/welcome' ? null : '/welcome';
      }
      if (session.status == AuthStatus.needsOnboarding) {
        return loc == '/onboarding' ? null : '/onboarding';
      }
      // Authenticated
      if (loc == '/splash' || loc == '/welcome' || loc == '/onboarding') {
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
        path: '/welcome',
        builder: (context, state) => const WelcomeAuthScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _SceneEchoNavShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (context, state) => ExploreScreen(
                  initialCollection: state.uri.queryParameters['collection'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/quote/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            QuoteDetailsScreen(quoteId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/movie/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            MovieDetailsScreen(movieId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/characters',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const CharacterExplorerScreen(),
      ),
      GoRoute(
        path: '/character/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            CharacterProfileScreen(characterId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/search',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/calendar',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const CalendarScreen(),
      ),
      GoRoute(
        path: '/share/:quoteId',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) =>
            ShareCardScreen(quoteId: state.pathParameters['quoteId']!),
      ),
    ],
  );
});

class _SceneEchoNavShell extends StatelessWidget {
  const _SceneEchoNavShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
