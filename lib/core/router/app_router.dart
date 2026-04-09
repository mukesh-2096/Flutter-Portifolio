import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_page.dart';

class AppRoute {
  static const String home = 'home';
  static const String about = 'about';
  static const String projects = 'projects';
  static const String skills = 'skills';
  static const String contact = 'contact';

  static const List<RouteItem> items = [
    RouteItem(home, 'Home'),
    RouteItem(about, 'About'),
    RouteItem(skills, 'Skills'),
    RouteItem(projects, 'Projects'),
    RouteItem(contact, 'Contact'),
  ];
}

class RouteItem {
  const RouteItem(this.name, this.label);

  final String name;
  final String label;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        name: AppRoute.home,
        path: '/',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        name: AppRoute.about,
        path: '/about',
        builder: (context, state) => const HomePage(initialSection: AppRoute.about),
      ),
      GoRoute(
        name: AppRoute.projects,
        path: '/projects',
        builder: (context, state) => const HomePage(initialSection: AppRoute.projects),
      ),
      GoRoute(
        name: AppRoute.skills,
        path: '/skills',
        builder: (context, state) => const HomePage(initialSection: AppRoute.skills),
      ),
      GoRoute(
        name: AppRoute.contact,
        path: '/contact',
        builder: (context, state) => const HomePage(initialSection: AppRoute.contact),
      ),
    ],
  );
});
