import 'package:flutter/material.dart';
import 'package:edc_frontline/services/user_service.dart';
import 'package:edc_frontline/utils/app_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final UserService _userService = UserService();

  @override
  void initState() {
    super.initState();
    _userService.authStateChanges.listen((user) async {
      if (!mounted) return; // Check if the widget is still mounted

      if (user == null) {
        // User is not logged in, go to login screen
        Navigator.of(context).pushReplacementNamed(AppRouter.loginRoute);
      } else {
        // User is logged in, go to dashboard screen
        Navigator.of(context).pushReplacementNamed(AppRouter.dashboardRoute);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: SizedBox.shrink(), // Removed CircularProgressIndicator
      ),
    );
  }
}
