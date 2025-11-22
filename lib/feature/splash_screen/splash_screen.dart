import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/remote/data/api_client.dart';
import '../auth/controller/auth_controller.dart';
import '../auth/presentation/screen/login_screen.dart';
import '../daily_popup_2/presentation/screen/how_are_you_feeling_today_screen.dart';
import '../nabber_screen.dart';// Import the AuthController

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    await Future.delayed(const Duration(seconds: 3)); // Keep splash delay

    final ApiClient apiClient = Get.find();
    debugPrint("token $apiClient");

    if (apiClient.token.isNotEmpty) {
      // Token exists → check mood status and navigate accordingly
      await _checkMoodStatus(); // Call _checkMoodStatus to check mood and navigate
    } else {
      // ❌ No token → go Onboarding/Login
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  Future<void> _checkMoodStatus() async {
    // Access the AuthController instance
    final authController = Get.find<AuthController>();

    // Call getSpecificMood() to check mood submission status
    await authController.getSpecificMood();

    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    final storedDateString = sharedPreferences.getString("IsLoggedInToday");

    // Get today's date as a string in YYYY-MM-DD format
    final today = DateTime.now();
    final todayDateString =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    // Check if the stored date matches today's date
    if (storedDateString == todayDateString) {
      // Check if mood is submitted today
      if (authController.isTodayMoodSubmitted.value) {
        Get.offAll(BottomNavBarScreen());
      } else {
        Get.offAll(MoodScreen());
      }
    } else {
      Get.offAll(MoodScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/image/Splash Screen2.png'),
          ),
        ],
      ),
    );
  }
}
