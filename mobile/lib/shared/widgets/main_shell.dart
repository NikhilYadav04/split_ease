import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../core/constants/colors.dart';
import '../../features/auth/presentation/screens/account_screen.dart';
import '../../features/rooms/presentation/screens/activity_screen.dart';
import '../../features/rooms/presentation/screens/home_screen.dart';
import '../../features/rooms/presentation/controllers/rooms_controller.dart';
import 'bottom_nav.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late final RoomsController _ctrl;

  static const _tabs = [
    HomeScreen(),
    ActivityScreen(),
    AccountScreen(),
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _ctrl = Get.find<RoomsController>();
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;

    return Obx(
      () => Scaffold(
        backgroundColor: SEColors.background,
        bottomNavigationBar: SEBottomNav(
          currentIndex: _ctrl.navIndex.value,
          sw: sw,
          sh: sh,
          onTap: _ctrl.onNavTap,
        ),
        body: IndexedStack(
          index: _ctrl.navIndex.value,
          children: _tabs,
        ),
      ),
    );
  }
}
