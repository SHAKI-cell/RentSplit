// lib/main.dart – App entry point, GetX bindings, routing, theme.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'config/app_colors.dart';
import 'controllers/auth_controller.dart';
import 'controllers/flat_controller.dart';
import 'controllers/expense_controller.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/flats/create_flat_screen.dart';
import 'screens/flats/join_flat_screen.dart';
import 'screens/flats/flat_detail_screen.dart';
import 'screens/flats/members_screen.dart';
import 'screens/expenses/expense_list_screen.dart';
import 'screens/expenses/add_expense_screen.dart';
import 'screens/reports/settlement_screen.dart';
import 'screens/settings/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RentSplitApp());
}

class RentSplitApp extends StatelessWidget {
  const RentSplitApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'RentSplit Proof',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      initialBinding: _AppBindings(),
      initialRoute: '/',
      getPages: [
        GetPage(name: '/', page: () => const SplashScreen()),
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/signup', page: () => const SignupScreen()),
        GetPage(name: '/home', page: () => const HomeScreen()),
        GetPage(name: '/create-flat', page: () => const CreateFlatScreen()),
        GetPage(name: '/join-flat', page: () => const JoinFlatScreen()),
        GetPage(name: '/flat-detail', page: () => const FlatDetailScreen()),
        GetPage(name: '/members', page: () => const MembersScreen()),
        GetPage(
            name: '/expenses', page: () => const ExpenseListScreen()),
        GetPage(
            name: '/add-expense', page: () => const AddExpenseScreen()),
        GetPage(
            name: '/settlement', page: () => const SettlementScreen()),
        GetPage(name: '/settings', page: () => const SettingsScreen()),
      ],
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

/// Initialise all GetX controllers once at startup.
class _AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<FlatController>(FlatController(), permanent: true);
    Get.put<ExpenseController>(ExpenseController(), permanent: true);
  }
}

