import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/urls.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../controller/7_days_chart_controller.dart';
import '../widgets/monthly_insights_widget.dart';
import '../widgets/mood_insights_chart_widget.dart';
import '../widgets/satisfaction_level_widget.dart';
import '../../home/controller/weekly_mood_controller.dart';

class MoodInsightScreen extends StatelessWidget {
  const MoodInsightScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SevenDaysChartController(apiClient: ApiClient(appBaseUrl: Urls.baseUrl, sharedPreferences: Get.find<SharedPreferences>() )));
    final WeeklyController weeklyController = Get.put(
      WeeklyController(
        apiClient: ApiClient(
          appBaseUrl: Urls.baseUrl,
          sharedPreferences: Get.find<SharedPreferences>(), // use GetX to inject prefs
        ),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 7 Day Mood Insights
              const Text(
                "7 day mood insights",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),

              SizedBox(
                height: 220,
                child: MoodInsightsChartWidget(),
              ),

              const SizedBox(height: 20),

              // Monthly Insights
               MonthlyInsightsWidget(),
              const SizedBox(height: 20),

              // Satisfaction Level
               const SatisfactionLevelWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
