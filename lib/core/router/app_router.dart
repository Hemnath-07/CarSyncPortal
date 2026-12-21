import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/customer_dashboard/presentation/customer_dashboard_screen.dart';
import '../../features/dealer_dashboard/presentation/dealer_dashboard_screen.dart';
import '../../features/owner_dashboard/presentation/owner_dashboard_screen.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      notifyListeners();
    });
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final user = authState.user;
      final location = state.matchedLocation;

      if (user == null) {
        return location == '/login' ? null : '/login';
      }

      final targetHome = user.role.homeRoute;

      if (location == '/' || location == '/login') {
        return targetHome;
      }

      if (location.startsWith('/owner') && !user.isOwner) {
        return targetHome;
      }
      if (location.startsWith('/dealer') && !user.isDealer) {
        return targetHome;
      }
      if (location.startsWith('/customer') && !user.isCustomer) {
        return targetHome;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/login',
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/owner',
        name: 'owner',
        builder: (context, state) => const OwnerDashboardScreen(),
      ),
      GoRoute(
        path: '/dealer',
        name: 'dealer',
        builder: (context, state) => const DealerDashboardScreen(),
      ),
      GoRoute(
        path: '/customer',
        name: 'customer',
        builder: (context, state) => const CustomerDashboardScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.route_outlined, size: 48),
              const SizedBox(height: 12),
              Text(
                'Page not found: ${state.uri}',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/login'),
                child: const Text('Return to Portal'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});
