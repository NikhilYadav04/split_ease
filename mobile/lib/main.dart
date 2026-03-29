import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/network/api_client.dart';
import 'core/network/auth_service.dart';
import 'core/utils/app_routes.dart';
import 'core/constants/colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  ApiClient.instance.init();

  // Route to home if a valid token already exists
  final loggedIn = await AuthService.instance.isLoggedIn();
  final initialRoute = loggedIn ? AppRoutes.main : AppRoutes.login;

  runApp(SplitEaseApp(initialRoute: initialRoute));
}

class SplitEaseApp extends StatelessWidget {
  final String initialRoute;
  const SplitEaseApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SplitEase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        scaffoldBackgroundColor: SEColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: SEColors.primary,
          surface: SEColors.surface,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: SEColors.background,
          elevation: 0,
          centerTitle: false,
          iconTheme: IconThemeData(color: SEColors.textPrimary),
          titleTextStyle: TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: SEColors.textPrimary,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: SEColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      initialRoute: initialRoute,
      getPages: AppRoutes.pages,
    );
  }
}
