import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../controller/setisfaction_controller.dart';

class SatisfactionLevelWidget extends StatelessWidget {
  const SatisfactionLevelWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      SatisfactionLevelController(apiClient: Get.find()),
    );

    return Obx(() {
      if (controller.isLoading.value) {
        return _buildSatisfactionShimmer();
      }

      final counts = controller.satisfactionCounts.value;

      final maxY = [
        counts.poor ?? 0,
        counts.average ?? 0,
        counts.good ?? 0,
        counts.veryGood ?? 0
      ].reduce((a, b) => a > b ? a : b);

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Satisfaction level",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (maxY + 1).toDouble(),
                  barTouchData: BarTouchData(enabled: false),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: const Color(0xFFE5E5E5), width: 1),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: const Color(0xFFEEEEEE),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  barGroups: [
                    _barGroup(0, counts.poor ?? 0),
                    _barGroup(1, counts.average ?? 0),
                    _barGroup(2, counts.good ?? 0),
                    _barGroup(3, counts.veryGood ?? 0),
                  ],
                  titlesData: FlTitlesData(
                    show: true,
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            "${value.toInt()}",
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF666666),
                            ),
                          );
                        },
                        reservedSize: 28,
                      ),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          switch (value.toInt()) {
                            case 0:
                              return _bottomTitle("Not Good At All");
                            case 1:
                              return _bottomTitle("Not So Good");
                            case 2:
                              return _bottomTitle("Good");
                            case 3:
                              return _bottomTitle("Very Good");
                          }
                          return const Text("");
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  // Shimmer effect for Satisfaction Level
  Widget _buildSatisfactionShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title shimmer
            Container(
              width: 150,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            // Chart area shimmer
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E5E5)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(4, (index) => Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Bar shimmer
                      Container(
                        width: 20,
                        height: 80 + (index * 20.0), // Different heights for variety
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Label shimmer
                      Container(
                        width: 60,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  )),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _barGroup(int x, int y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y.toDouble(),
          width: 20,
          color: const Color(0xFF6A5ACD),
          borderRadius: BorderRadius.circular(2),
        )
      ],
    );
  }

  Widget _bottomTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          color: Color(0xFF666666),
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}