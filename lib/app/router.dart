import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/orders/presentation/checkout_screen.dart';
import '../features/orders/presentation/order_details_screen.dart';
import '../features/orders/presentation/order_history_screen.dart';
import '../features/orders/presentation/payment_cancel_screen.dart';
import '../features/orders/presentation/payment_success_screen.dart';
import '../features/pets/presentation/add_pet_screen.dart';
import '../features/pets/presentation/edit_pet_screen.dart';
import '../features/pets/presentation/health_record_screen.dart';
import '../features/pets/presentation/pet_details_screen.dart';
import '../features/pets/presentation/pets_screen.dart';
import '../features/pets/presentation/vaccination_history_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/services/presentation/booking_confirmation_screen.dart';
import '../features/services/presentation/booking_form_screen.dart';
import '../features/services/presentation/booking_history_screen.dart';
import '../features/services/presentation/service_details_screen.dart';
import '../features/services/presentation/services_screen.dart';
import '../features/shop/presentation/cart_screen.dart';
import '../features/shop/presentation/product_details_screen.dart';
import '../features/shop/presentation/shop_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import 'app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authUser = ref.watch(authUserProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final location = state.matchedLocation;
      const publicRoutes = {
        '/',
        '/login',
        '/signup',
        '/forgot-password',
      };

      if (authUser == null && !publicRoutes.contains(location)) {
        return '/login';
      }

      if (authUser != null &&
          publicRoutes.contains(location) &&
          location != '/') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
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
                path: '/shop',
                builder: (context, state) => const ShopScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/services',
                builder: (context, state) => const ServicesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/pets',
                builder: (context, state) => const PetsScreen(),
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
        path: '/shop/product/:productId',
        builder: (context, state) => ProductDetailsScreen(
          productId: state.pathParameters['productId']!,
        ),
      ),
      GoRoute(
        path: '/shop/cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/shop/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/services/details/:serviceId',
        builder: (context, state) => ServiceDetailsScreen(
          serviceId: state.pathParameters['serviceId']!,
        ),
      ),
      GoRoute(
        path: '/services/book/:serviceId',
        builder: (context, state) => BookingFormScreen(
          serviceId: state.pathParameters['serviceId']!,
        ),
      ),
      GoRoute(
        path: '/services/history',
        builder: (context, state) => const BookingHistoryScreen(),
      ),
      GoRoute(
        path: '/services/booking-confirmation',
        builder: (context, state) => BookingConfirmationScreen(
          payload: state.extra is BookingConfirmationPayload
              ? state.extra as BookingConfirmationPayload
              : const BookingConfirmationPayload(),
        ),
      ),
      GoRoute(
        path: '/pets/add',
        builder: (context, state) => const AddPetScreen(),
      ),
      GoRoute(
        path: '/pets/edit/:petId',
        builder: (context, state) => EditPetScreen(
          petId: state.pathParameters['petId']!,
        ),
      ),
      GoRoute(
        path: '/pets/details/:petId',
        builder: (context, state) => PetDetailsScreen(
          petId: state.pathParameters['petId']!,
        ),
      ),
      GoRoute(
        path: '/pets/health/:petId',
        builder: (context, state) => HealthRecordScreen(
          petId: state.pathParameters['petId']!,
        ),
      ),
      GoRoute(
        path: '/pets/vaccinations/:petId',
        builder: (context, state) => VaccinationHistoryScreen(
          petId: state.pathParameters['petId']!,
        ),
      ),
      GoRoute(
        path: '/orders/history',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/orders/details/:orderId',
        builder: (context, state) => OrderDetailsScreen(
          orderId: state.pathParameters['orderId']!,
        ),
      ),
      GoRoute(
        path: '/payment/success',
        builder: (context, state) => PaymentSuccessScreen(
          orderId: state.uri.queryParameters['orderId'] ?? '',
          checkoutSessionId:
              state.uri.queryParameters['session_id'] ?? 'demo-session',
        ),
      ),
      GoRoute(
        path: '/payment/cancel',
        builder: (context, state) => PaymentCancelScreen(
          orderId: state.uri.queryParameters['orderId'] ?? '',
        ),
      ),
    ],
  );
});