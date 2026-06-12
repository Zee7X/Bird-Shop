import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/auth_service.dart';

import '../../screens/splash_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';

import '../../screens/user/home_screen.dart';
import '../../screens/user/product_detail_screen.dart';
import '../../screens/user/cart_screen.dart';
import '../../screens/user/checkout_screen.dart';
import '../../screens/user/upload_payment_screen.dart';
import '../../screens/user/order_list_screen.dart';
import '../../screens/user/order_detail_screen.dart';
import '../../screens/user/wishlist_screen.dart';
import '../../screens/user/profile_screen.dart';
import '../../screens/user/all_products_screen.dart';
import '../../screens/user/notification_screen.dart';
import '../../screens/user/help_center_screen.dart';
import '../../screens/user/main_shell_screen.dart';
import '../../widgets/fade_indexed_stack.dart';

import '../../screens/admin/admin_home_screen.dart';
import '../../screens/admin/product_form_screen.dart';
import '../../screens/admin/order_verification_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final session = Supabase.instance.client.auth.currentSession;
      final isAuth = session != null;
      final isSplash = state.fullPath == '/';
      final isAuthRoute = state.fullPath == '/login' || state.fullPath == '/register';

      // Allow splash screen to handle initial routing
      if (isSplash) return null;

      if (!isAuth) return isAuthRoute ? null : '/login';

      try {
        final role = await AuthService().getRole();
        if (role == 'admin' && !(state.fullPath?.startsWith('/admin') ?? false)) {
          return '/admin';
        }
        if (role == 'user' && !(state.fullPath?.startsWith('/user') ?? false)) {
          return '/user';
        }
      } catch (e) {
        // If role fetch fails, might need to re-login
        if (!isAuthRoute) return '/login';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const SplashScreen(),
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: animation,
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: animation,
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const RegisterScreen(),
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: animation,
            child: child,
          ),
        ),
      ),

      // USER SHELL ROUTE (Bottom Navigation Bar)
      StatefulShellRoute(
        navigatorContainerBuilder: (context, navigationShell, children) {
          return FadeIndexedStack(
            index: navigationShell.currentIndex,
            children: children,
          );
        },
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/user',
                pageBuilder: (context, state) => CustomTransitionPage(
                  child: const HomeScreen(),
                  transitionsBuilder: (context, animation, _, child) => FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/user/orders',
                pageBuilder: (context, state) => CustomTransitionPage(
                  child: const OrderListScreen(),
                  transitionsBuilder: (context, animation, _, child) => FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/user/wishlist',
                pageBuilder: (context, state) => CustomTransitionPage(
                  child: const WishlistScreen(),
                  transitionsBuilder: (context, animation, _, child) => FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/user/profile',
                pageBuilder: (context, state) => CustomTransitionPage(
                  child: const ProfileScreen(),
                  transitionsBuilder: (context, animation, _, child) => FadeTransition(
                    opacity: animation,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),

      // USER DETAIL ROUTES (Without Bottom Navigation Bar)
      GoRoute(
        path: '/user/product/:id',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: ProductDetailScreen(productId: state.pathParameters['id']!),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '/user/cart',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const CartScreen(),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '/user/checkout',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const CheckoutScreen(),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '/user/upload-payment/:orderId',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: UploadPaymentScreen(orderId: state.pathParameters['orderId']!),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '/user/order/:id',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: OrderDetailScreen(orderId: state.pathParameters['id']!),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '/user/all-products',
        builder: (context, state) => AllProductsScreen(
          initialCategory: state.uri.queryParameters['category'],
        ),
      ),
      GoRoute(
        path: '/user/notifications',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const NotificationScreen(),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),
      GoRoute(
        path: '/user/help-center',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const HelpCenterScreen(),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: child,
          ),
        ),
      ),

      // ADMIN ROUTES
      GoRoute(
        path: '/admin',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const AdminHomeScreen(),
          transitionsBuilder: (context, animation, _, child) => FadeTransition(
            opacity: animation,
            child: child,
          ),
        ),
        routes: [
          GoRoute(
            path: 'product/add',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const ProductFormScreen(),
              transitionsBuilder: (context, animation, _, child) => SlideTransition(
                position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                    .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
                child: child,
              ),
            ),
          ),
          GoRoute(
            path: 'product/edit/:id',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: ProductFormScreen(productId: state.pathParameters['id']),
              transitionsBuilder: (context, animation, _, child) => SlideTransition(
                position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                    .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
                child: child,
              ),
            ),
          ),
          GoRoute(
            path: 'order-verification/:id',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: OrderVerificationScreen(orderId: state.pathParameters['id']!),
              transitionsBuilder: (context, animation, _, child) => SlideTransition(
                position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                    .animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
                child: child,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
