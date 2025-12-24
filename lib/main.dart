import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uts_kelompok1/screens/auth/create_account_screen.dart';
import 'package:uts_kelompok1/screens/auth/signin_screen.dart';
import 'package:uts_kelompok1/screens/account/profile_screen.dart';
import 'package:uts_kelompok1/screens/cart/cart_screen.dart';
import 'package:uts_kelompok1/screens/cart/checkout_screen.dart';
import 'package:uts_kelompok1/screens/home/home_screen.dart';
import 'package:uts_kelompok1/screens/onboarding/onboarding_page_view.dart';
import 'package:uts_kelompok1/screens/reviews/write_review_screen.dart';
import 'package:uts_kelompok1/services/index.dart';
import 'package:uts_kelompok1/providers/product_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  final apiClient = ApiClient();
  final authService = AuthService(apiClient: apiClient);
  await authService.initialize();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider.value(value: authService),
        ChangeNotifierProvider(
          create: (_) => UserService(apiClient: apiClient),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kede - Grocery App',
      initialRoute: '/welcome',
      routes: {
        '/welcome': (context) => const OnboardingPageView(),
        '/signin': (context) => const SignInScreen(),
        '/create-account': (context) => const CreateAccountScreen(),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/write-review': (context) => const WriteReviewScreen(),
      },
      theme: ThemeData(
        primaryColor: const Color(0xFF6BBE3D),
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF6BBE3D),
          secondary: const Color(0xFF2C3E50),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6BBE3D),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            minimumSize: const Size(double.infinity, 56),
          ),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
          bodyLarge: TextStyle(
            color: Color(0xFF7F8C8D),
            fontSize: 16,
          ),
          labelLarge: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
      home: const OnboardingPageView(),
    );
  }
}
