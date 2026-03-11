import '../../features/cards/presentation/screens/card_detail_screen.dart';
import '../../features/links/presentation/screens/link_manager_screen.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/screens/login_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/splash/presentation/screens/splash_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/cards/:cardId',
      builder: (context, state) {
        final cardId = state.pathParameters['cardId']!;
        return CardDetailScreen(cardId: cardId);
      },
    ),
    GoRoute(
      path: '/links',
      builder: (context, state) => const LinkManagerScreen(),
    ),
  ],
);
