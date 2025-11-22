import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

import '../controller/7_days_chart_controller.dart';

class MoodInsightsChartWidget extends StatefulWidget {
  const MoodInsightsChartWidget({super.key});

  @override
  State<MoodInsightsChartWidget> createState() => _MoodInsightsChartWidgetState();
}

class _MoodInsightsChartWidgetState extends State<MoodInsightsChartWidget> {
  final SevenDaysChartController _controller = Get.find<SevenDaysChartController>();
  int? _touchedSpotIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.fetchWeeklyData();
    });
  }

  Color _colorForMood(String mood) {
    switch (mood) {
      case "😊 Happy":
        return Colors.yellow;
      case "❤️ Romantic":
        return Colors.pinkAccent;
      case "🤩 Excited":
        return Colors.orangeAccent;
      case "🤪 Weird":
        return Colors.deepPurpleAccent;
      case "🌈 Hopeful":
        return Colors.lightBlueAccent;
      case "😴 Sleepy":
        return Colors.indigo;
      case "😫 Stressed":
        return Colors.brown;
      case "😡 Angry":
        return Colors.redAccent;
      case "😐 Neutral":
        return Colors.grey;
      case "😢 Sad":
        return Colors.blue;
      case "😌 Relaxed":
        return Colors.teal;
      case "💪 Motivated":
        return Colors.green;
      case "🎨 Creative":
        return Colors.purple;
      case "🤔 Thoughtful":
        return Colors.cyan;
      case "🪞 Reflective":
        return Colors.deepOrangeAccent;
      case "😔 Pensive":
        return Colors.blueGrey;
      case "🌙 Dreamy":
        return Colors.indigoAccent;
      case "🕰️ Nostalgic":
        return Colors.amber;
      case "😭 Emotional":
        return Colors.redAccent;
      case "😰 Anxious":
        return Colors.deepOrange;
      case "😕 Confused":
        return Colors.lime;
      case "😤 Frustrated":
        return Colors.red.shade700;
      case "🤡 Silly":
        return Colors.pink;
      case "🧐 Curious":
        return Colors.lightGreen;
      case "🏞️ Adventurous":
        return Colors.blueAccent;
      default:
        return Colors.orange;
    }
  }

  int _moodToLevel(String mood) {
    String moodLower = mood.toLowerCase();
    
    // Level 1 (1.0) - Very Negative (Red category)
    if (moodLower.contains('angry') || moodLower.contains('😡') || 
        moodLower.contains('frustrated') || moodLower.contains('😤') ||
        moodLower.contains('sad') || moodLower.contains('😢') ||
        moodLower.contains('emotional') || moodLower.contains('😭')) {
      return 1;
    }
    
    // Level 2 (2.0) - Negative (Orange category)
    if (moodLower.contains('anxious') || moodLower.contains('😰') ||
        moodLower.contains('stressed') || moodLower.contains('😫') ||
        moodLower.contains('confused') || moodLower.contains('😕')) {
      return 2;
    }
    
    // Level 3 (3.0) - Low Energy (Blue category)
    if (moodLower.contains('sleepy') || moodLower.contains('😴') ||
        moodLower.contains('pensive') || moodLower.contains('😔') ||
        moodLower.contains('dreamy') || moodLower.contains('🌙')) {
      return 3;
    }
    
    // Level 4 (4.0) - Neutral (Grey category)
    if (moodLower.contains('neutral') || moodLower.contains('😐') ||
        moodLower.contains('thoughtful') || moodLower.contains('🤔') ||
        moodLower.contains('reflective') || moodLower.contains('🪞') ||
        moodLower.contains('nostalgic') || moodLower.contains('🕰️')) {
      return 4;
    }
    
    // Level 5 (5.0) - Positive (Green category)
    if (moodLower.contains('relaxed') || moodLower.contains('😌') ||
        moodLower.contains('motivated') || moodLower.contains('💪') ||
        moodLower.contains('curious') || moodLower.contains('🧐')) {
      return 5;
    }
    
    // Level 6 (6.0) - High Energy (Yellow category)
    if (moodLower.contains('happy') || moodLower.contains('😊') ||
        moodLower.contains('excited') || moodLower.contains('🤩') ||
        moodLower.contains('creative') || moodLower.contains('🎨') ||
        moodLower.contains('adventurous') || moodLower.contains('🏞️')) {
      return 6;
    }
    
    // Level 7 (7.0) - Very Positive (Pink category)
    if (moodLower.contains('romantic') || moodLower.contains('❤️') ||
        moodLower.contains('hopeful') || moodLower.contains('🌈') ||
        moodLower.contains('silly') || moodLower.contains('🤡') ||
        moodLower.contains('weird') || moodLower.contains('🤪')) {
      return 7;
    }
    
    return 4; // Default to neutral level
  }

  Color _getLevelColor(int level) {
    switch (level) {
      case 1: return Colors.red; // Very Negative
      case 2: return Colors.orange; // Negative
      case 3: return Colors.blue; // Low Energy
      case 4: return Colors.grey; // Neutral
      case 5: return Colors.green; // Positive
      case 6: return Colors.yellow; // High Energy
      case 7: return Colors.pink; // Very Positive
      default: return Colors.grey;
    }
  }

  String _getLevelEmoji(int level) {
    switch (level) {
      case 1: return '😡'; // Very Negative
      case 2: return '😰'; // Negative
      case 3: return '😴'; // Low Energy
      case 4: return '😐'; // Neutral
      case 5: return '😌'; // Positive
      case 6: return '😊'; // High Energy
      case 7: return '❤️'; // Very Positive
      default: return '😐';
    }
  }

  double _moodToValue(String mood) {
    return _moodToLevel(mood).toDouble();
  }

  String _moodToEmoji(String mood) {
    // Extract emoji from mood string if it exists
    RegExp emojiRegex = RegExp(r'[\u{1F600}-\u{1F64F}]|[\u{1F300}-\u{1F5FF}]|[\u{1F680}-\u{1F6FF}]|[\u{1F1E0}-\u{1F1FF}]|[\u{2600}-\u{26FF}]|[\u{2700}-\u{27BF}]', unicode: true);
    Match? match = emojiRegex.firstMatch(mood);
    if (match != null) {
      return match.group(0)!;
    }
    
    // Fallback emoji mapping
    String moodLower = mood.toLowerCase();
    if (moodLower.contains('sad')) return '😢';
    if (moodLower.contains('happy')) return '😊';
    if (moodLower.contains('angry')) return '😡';
    if (moodLower.contains('sleepy') || moodLower.contains('tired')) return '😴';
    if (moodLower.contains('excited')) return '🤩';
    if (moodLower.contains('anxious')) return '😰';
    if (moodLower.contains('relaxed')) return '😌';
    if (moodLower.contains('weird')) return '🤪';
    
    return '😐'; // Default neutral
  }

  String _convertDateToWeekday(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return "";
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('E').format(date); // Sun, Mon, Tue...
    } catch (e) {
      return "";
    }
  }

  String _getDayName(int index, List<dynamic> weeklyData) {
    if (index < 0 || index >= weeklyData.length) return '';

    final data = weeklyData[index];
    final Map<String, dynamic> dataMap = data.toJson();

    // Try to get date from the data
    if (dataMap.containsKey('date') && dataMap['date'] != null) {
      return _convertDateToWeekday(dataMap['date'].toString());
    }

    // Fallback to index-based day names
    final dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return index < dayNames.length ? dayNames[index] : 'Day ${index + 1}';
  }

  // Shimmer effect for Mood Insights Chart
  Widget _buildChartShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: SizedBox(
          height: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Chart area shimmer
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.withOpacity(0.3)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Bottom labels shimmer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(7, (index) => Container(
                  width: 30,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_controller.isLoading.value) {
        return _buildChartShimmer();
      }

      if (_controller.errorMessage.value.isNotEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade400, size: 48),
              const SizedBox(height: 16),
              Text(
                'Error: ${_controller.errorMessage.value}',
                style: TextStyle(color: Colors.red.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      }

      if (_controller.weeklyData.isEmpty) {
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.mood, color: Colors.grey, size: 48),
              SizedBox(height: 16),
              Text(
                'No mood data available',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
        );
      }

      final uniqueWeeklyData = <String, dynamic>{};
      for (var data in _controller.weeklyData) {
        final Map<String, dynamic> dataMap = data.toJson();
        String dateKey = '';

        if (dataMap.containsKey('date') && dataMap['date'] != null) {
          try {
            final date = DateTime.parse(dataMap['date'].toString());
            dateKey = DateFormat('yyyy-MM-dd').format(date);
          } catch (e) {
            continue;
          }
        }

        if (dateKey.isNotEmpty) {
          uniqueWeeklyData[dateKey] = data;
        }
      }

      // Sort by date and take last 7 days (current day should be last)
      final sortedEntries = uniqueWeeklyData.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      
      final weeklyData = sortedEntries.length > 7
          ? sortedEntries.sublist(sortedEntries.length - 7).map((e) => e.value).toList()
          : sortedEntries.map((e) => e.value).toList();

      List<FlSpot> spots = [];
      for (int i = 0; i < weeklyData.length; i++) {
        final data = weeklyData[i];
        spots.add(FlSpot(i.toDouble(), _moodToValue(data.mood)));
      }

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 1,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: Colors.grey.withOpacity(0.2),
                  strokeWidth: 1,
                );
              },
            ),
            borderData: FlBorderData(
              show: true,
              border: Border(
                bottom: BorderSide(color: Colors.grey.withOpacity(0.3), width: 1),
                left: BorderSide(color: Colors.grey.withOpacity(0.3), width: 1),
              ),
            ),
            titlesData: FlTitlesData(
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 50,
                  interval: 1,
                  getTitlesWidget: (value, _) {
                    final level = value.toInt();
                    if (level >= 1 && level <= 7) {
                      return Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _getLevelColor(level).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getLevelEmoji(level),
                          style: const TextStyle(fontSize: 16),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (value, _) {
                    if (value.toInt() >= 0 && value.toInt() < weeklyData.length) {
                      final dayName = _getDayName(value.toInt(), weeklyData);
                      final isToday = value.toInt() == weeklyData.length - 1;
                      
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          dayName,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                            color: isToday ? Colors.deepPurpleAccent : Colors.grey.shade600,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                isCurved: true,
                curveSmoothness: 0.35,
                spots: spots,
                barWidth: 4,
                color: Colors.deepPurpleAccent,
                gradient: LinearGradient(
                  colors: [
                    Colors.deepPurpleAccent.withOpacity(0.8),
                    Colors.purpleAccent.withOpacity(0.6),
                  ],
                ),
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) {
                    if (index < weeklyData.length) {
                      final moodData = weeklyData[index];
                      final moodColor = _colorForMood(moodData.mood);
                      final isToday = index == weeklyData.length - 1;
                      final isTouched = _touchedSpotIndex == index;
                      
                      return FlDotCirclePainter(
                        radius: isTouched ? 10 : (isToday ? 8 : 6),
                        color: moodColor,
                        strokeWidth: isTouched ? 4 : (isToday ? 3 : 2),
                        strokeColor: Colors.white,
                      );
                    }
                    return FlDotCirclePainter(
                      radius: 6,
                      color: Colors.deepPurpleAccent,
                      strokeWidth: 2,
                      strokeColor: Colors.white,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.deepPurpleAccent.withOpacity(0.1),
                      Colors.deepPurpleAccent.withOpacity(0.05),
                    ],
                  ),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              enabled: true,
              touchSpotThreshold: 50, // Larger touch area
              getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
                return spotIndexes.map((spotIndex) {
                  return TouchedSpotIndicatorData(
                    FlLine(
                      color: Colors.deepPurpleAccent.withOpacity(0.5),
                      strokeWidth: 2,
                      dashArray: [5, 5],
                    ),
                    FlDotData(
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                        radius: 12,
                        color: Colors.deepPurpleAccent,
                        strokeWidth: 4,
                        strokeColor: Colors.white,
                      ),
                    ),
                  );
                }).toList();
              },
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (touchedSpot) => Colors.deepPurpleAccent.withOpacity(0.9),
                tooltipPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                tooltipMargin: 8,
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((touchedSpot) {
                    final index = touchedSpot.spotIndex;
                    if (index >= weeklyData.length) return null;
                    
                    final moodInfo = weeklyData[index];
                    final dayName = _getDayName(index, weeklyData);
                    final emoji = _moodToEmoji(moodInfo.mood);
                    final isToday = index == weeklyData.length - 1;

                    return LineTooltipItem(
                      '${isToday ? "Today" : dayName}\n$emoji ${moodInfo.mood}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    );
                  }).toList();
                },
              ),
              handleBuiltInTouches: true,
              touchCallback: (event, response) {
                setState(() {
                  if (response != null && 
                      response.lineBarSpots != null && 
                      response.lineBarSpots!.isNotEmpty) {
                    _touchedSpotIndex = response.lineBarSpots!.first.spotIndex;
                  } else {
                    _touchedSpotIndex = null;
                  }
                });
              },
            ),
            minY: 0.5,
            maxY: 7.5, // Updated to accommodate 7 levels
            minX: -0.2,
            maxX: weeklyData.length > 0 ? weeklyData.length - 0.8 : 6.8,
          ),
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOutCubic,
        ),
      );
    });
  }
}