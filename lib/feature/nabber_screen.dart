import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'home/screen/home_screen.dart';
import 'insight/screen/insight_screen.dart';
import 'mood_details_list/screen/mood_details_list.dart';
import 'profile/screens/profile_screen.dart';

class BottomNavBarScreen extends StatefulWidget {
  const BottomNavBarScreen({super.key});

  @override
  State<BottomNavBarScreen> createState() => _BottomNavBarScreenState();
}

class _BottomNavBarScreenState extends State<BottomNavBarScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    HomeDashboardScreen(),
    MoodInsightScreen(),
    MoodDetailsList(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        color: AppColors.background,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(4, (index) {
            // Define asset image paths for both normal and selected states
            final iconAssets = [
              'assets/icon/home.png',          // Normal home icon
              'assets/icon/insight.png',      // Normal calendar icon
              'assets/icon/mood.png',          // Normal chat icon
              'assets/icon/profile.png',       // Normal profile icon
            ];

            final selectedIconAssets = [
              'assets/icon/selected_home.png',     // Selected home icon (blue)
              'assets/icon/selected_insight.png', // Selected calendar icon (blue)
              'assets/icon/Selected_mood.png',     // Selected chat icon (blue)
              'assets/icon/Selected_Profile.png',  // Selected profile icon (blue)
            ];

            final isSelected = _currentIndex == index;

            return GestureDetector(
              onTap: () => setState(() => _currentIndex = index),
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.transparent : Colors.transparent,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Use Image.asset for the icons with color filtering for selection
                    Image.asset(
                      isSelected ? selectedIconAssets[index] : iconAssets[index],
                      width: 60,
                      height: 60, // Apply blue tint if selected
                    ),
                    const SizedBox(height: 6),
                    // Animated underline indicator
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 3,
                      width: isSelected ? 40 : 0,
                      decoration: BoxDecoration(
                        color: AppColors.otpborder,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}