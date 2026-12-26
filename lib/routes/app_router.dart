import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/vault/presentation/vault_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) =>
          const VaultScreen(),
    ),
  ],
);
