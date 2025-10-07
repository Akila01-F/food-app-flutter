import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../screens/main_navigation_screen.dart';
import '../screens/home_screen.dart';
import '../screens/menu_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/item_detail_screen.dart';
import '../screens/device_info_screen.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';
import '../providers/auth_provider.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final authProvider = context.read<AuthProvider>();
      final isAuthenticated = authProvider.isAuthenticated;
      final isAuthRoute = state.fullPath?.startsWith('/auth') ?? false;
      final isLoginRoute = state.fullPath == '/login';
      final isSignupRoute = state.fullPath == '/signup';

      // If not authenticated and not on auth routes, redirect to login
      if (!isAuthenticated && !isAuthRoute && !isLoginRoute && !isSignupRoute) {
        return '/login';
      }

      // If authenticated and on auth routes, redirect to home
      if (isAuthenticated && (isAuthRoute || isLoginRoute || isSignupRoute)) {
        return '/';
      }

      return null;
    },
    routes: [
      // Authentication routes (non-protected)
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        name: 'auth-login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/signup',
        name: 'auth-signup',
        builder: (context, state) => const SignupScreen(),
      ),

      // Main app routes (protected - require authentication)
      ShellRoute(
        builder: (context, state, child) {
          return MainNavigationScreen(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            name: 'home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/menu',
            name: 'menu',
            builder: (context, state) => const MenuScreen(),
          ),
          GoRoute(
            path: '/cart',
            name: 'cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/item/:id',
        name: 'item-detail',
        builder: (context, state) {
          final itemId = state.pathParameters['id']!;
          return ItemDetailScreen(itemId: itemId);
        },
      ),
      GoRoute(
        path: '/device-info',
        name: 'device-info',
        builder: (context, state) => const DeviceInfoScreen(),
      ),
    ],
  );
}
