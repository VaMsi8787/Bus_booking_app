import 'package:flutter/material.dart';
import 'utility/fields/app_routes.dart';
import 'utility/colors/app_colors.dart';
import 'splash/splash_screen.dart';
import 'api manager/auth/ui/get_started.dart';
import 'api manager/auth/ui/enter_phone_otp.dart';
import 'api manager/auth/ui/create_account.dart';
import 'navbar/screen/navbar_screen.dart';

void main() {
  runApp(const WeeBusApp());
}

class WeeBusApp extends StatelessWidget {
  const WeeBusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WeeBus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryDark),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: AppColors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.textDark),
          titleTextStyle: TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryDark,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
        ),
        useMaterial3: true,
      ),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashScreen(),
        AppRoutes.getStarted: (_) => const GetStarted(),
        AppRoutes.enterPhone: (_) => const EnterPhoneNumber(),
        AppRoutes.createAccount: (_) => const CreateAccount(),
        AppRoutes.navbar: (_) => const NavbarScreen(),
      },
    );
  }
}
