import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../screens/chat_screen.dart';
import '../../screens/conversations_screen.dart';
import '../../screens/splash_screen.dart';
import '../logger/talker.dart';

part 'app_router.g.dart';

class TalkerNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    appTalker.info('Push: ${route.settings.name ?? route.settings}');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    appTalker.info('Pop: ${route.settings.name ?? route.settings}');
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    appTalker.info('Replace: ${newRoute?.settings.name}');
  }
}

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    observers: [TalkerNavigatorObserver()],
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'chat',
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: '/conversations',
        name: 'conversations',
        builder: (context, state) => const ConversationsScreen(),
      ),
    ],
  );
}