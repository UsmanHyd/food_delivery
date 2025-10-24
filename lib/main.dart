import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'screens/customer_dashboard_screen.dart';
import 'screens/rider_dashboard_new.dart';
import 'firebase.dart';
import 'screens/menu_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/order_confirmation_screen.dart';
import 'screens/role_selection_screen.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/profile_service.dart';
import 'services/order_service.dart';
import 'services/cart_request_service.dart';
import 'screens/splash_screen.dart';
import 'screens/orders_profile_screen.dart';
import 'screens/profile_creation_screen.dart';
import 'screens/profile_display_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    print('Firebase initialized successfully');

    // Wait a bit more to ensure Firebase is fully ready
    await Future.delayed(const Duration(milliseconds: 500));
  } catch (e) {
    print('Firebase initialization error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Global navigation key for sign out functionality
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // Ensure we're not in debug mode with hot reload issues
    if (kDebugMode) {
      print('MyApp: Building app widget');
    }
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => CartService()),
        ChangeNotifierProvider(create: (context) => ProfileService()),
        ChangeNotifierProvider(create: (context) => OrderService()),
        ChangeNotifierProvider(create: (context) => CartRequestService()),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        scaffoldMessengerKey: FirebaseAuthService.messengerKey ??=
            GlobalKey<ScaffoldMessengerState>(),
        title: 'FarooqFood',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFF4B3E),
            primary: const Color(0xFFFF4B3E),
            secondary: const Color(0xFFFFC529),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          textTheme: Typography.blackMountainView,
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF4B3E),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        home: const SplashScreen(),
        routes: {
          '/role': (_) => const RoleSelectionScreen(),
          '/auth': (BuildContext context) {
            final Object? args = ModalRoute.of(context)?.settings.arguments;
            final AuthScreenArgs parsed = (args is AuthScreenArgs)
                ? args
                : const AuthScreenArgs(role: UserRole.customer);
            return AuthScreen(args: parsed);
          },
          '/home': (_) => const CustomerDashboardScreen(),
          '/customer': (_) => const CustomerDashboardScreen(),
          '/rider': (_) => const RiderDashboardNew(),
          '/menu': (_) => const MenuScreen(),
          '/cart': (_) => const CartScreen(),
          '/order-confirmation': (_) => const OrderConfirmationScreen(),
          '/orders-profile': (_) => const OrdersProfileScreen(),
          '/profile-creation': (_) => const ProfileCreationScreen(),
          '/profile-display': (_) => const ProfileDisplayScreen(),
        },
      ),
    );
  }
}
