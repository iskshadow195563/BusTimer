import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/models/bus_route.dart';
import '../presentation/screens/about_screen.dart';
import '../presentation/screens/background_crop_screen.dart';
import '../presentation/screens/home_screen.dart';
import '../presentation/screens/route_detail_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/background-crop',
        builder: (context, state) => const BackgroundCropScreen(),
      ),
      GoRoute(path: '/about', builder: (context, state) => const AboutScreen()),
      GoRoute(
        path: '/route',
        builder: (context, state) {
          final route = state.extra;
          if (route is! BusRoute) return const HomeScreen();
          return RouteDetailScreen(route: route);
        },
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('找不到頁面：${state.uri.path}'))),
  );
});
