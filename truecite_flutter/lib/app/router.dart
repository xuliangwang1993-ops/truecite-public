import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/home_screen.dart';
import '../screens/method_screen.dart';
import '../screens/pricing_screen.dart';
import '../screens/security_screen.dart';
import '../screens/try_screen.dart';
import '../theme/tokens.dart';

CustomTransitionPage<void> _fade(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: Motion.base,
    reverseTransitionDuration: Motion.fast,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(parent: animation, curve: Motion.ease);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.015), end: Offset.zero)
              .animate(curved),
          child: child,
        ),
      );
    },
  );
}

final router = GoRouter(
  routes: [
    GoRoute(
        path: '/',
        pageBuilder: (context, s) => _fade(s, const HomeScreen())),
    GoRoute(
        path: '/try', pageBuilder: (context, s) => _fade(s, const TryScreen())),
    GoRoute(
        path: '/method',
        pageBuilder: (context, s) => _fade(s, const MethodScreen())),
    GoRoute(
        path: '/pricing',
        pageBuilder: (context, s) => _fade(s, const PricingScreen())),
    GoRoute(
        path: '/security',
        pageBuilder: (context, s) => _fade(s, const SecurityScreen())),
  ],
);
