import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:shimmer/shimmer.dart';
import '../controller/weekly_avarage_controller.dart';

class WeeklyMoodOverview extends StatelessWidget {
  const WeeklyMoodOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final WeeklyAverageController controller = Get.find();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchWeeklyAverage();
    });

    Size size = MediaQuery.of(context).size;

    return Obx(() {
      if (controller.isLoading.value) {
        return _buildWeeklyMoodShimmer(size);
      }

      if (controller.errorMessage.isNotEmpty) {
        return Center(
          child: Text(
            controller.errorMessage.value,
            style: const TextStyle(color: Colors.red),
          ),
        );
      }

      final data = controller.weeklyAverage.value?.data;
      if (data == null)
        return const Center(child: Text("No weekly data available"));

      final moodCounts = data.moodCounts ?? {};
      final totalDays = data.totalDays ?? 1;
      final topMood = data.topMood?.mood ?? "No Mood";
      final topMoodEmoji = topMood.isNotEmpty ? topMood.characters.first : "😐";

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEEE5FF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left Side
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: size.height * 0.05,
                    width: size.width * 0.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4EEFF),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Center(
                      child: Text(
                        "Weekly Mood Overview",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF818181),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Your top mood: $topMood",
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: moodCounts.entries.isNotEmpty
                        ? moodCounts.entries
                              .map((e) => moodDot(e.key, _colorForMood(e.key)))
                              .toList()
                        : [const Text("No detailed counts yet")],
                  ),
                ],
              ),
            ),

            // Right Side Circular Percent Indicator
            SizedBox(
              width: size.width * 0.35,
              height: size.height * 0.2,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ..._buildMoodCircles(moodCounts, totalDays),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(topMoodEmoji, style: const TextStyle(fontSize: 40)),
                      const SizedBox(height: 4),
                      Text(
                        topMood
                            .replaceAll(
                              RegExp(
                                r'[\u{1F600}-\u{1F64F}]|'
                                r'[\u{1F300}-\u{1F5FF}]|'
                                r'[\u{1F680}-\u{1F6FF}]|'
                                r'[\u{1F1E0}-\u{1F1FF}]',
                                unicode: true,
                              ),
                              '',
                            )
                            .trim(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  // Dot widget
  Widget moodDot(String label, Color color) {
    Size size = MediaQuery.of(Get.context!).size;

    // Remove any emoji characters from the label
    final moodName = label.replaceAll(RegExp(r'[^\w\s]+'), '').trim();

    return SizedBox(
      child: Row(
        children: [
          Container(
            width: size.width * 0.05,
            height: size.height * 0.04,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(moodName, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }

  // Switch-case for mood color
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

  // Build multi-color circular segments
  List<Widget> _buildMoodCircles(Map<String, int> moodCounts, int totalDays) {
    double startPercent = 0;
    List<Widget> circles = [];

    moodCounts.forEach((mood, count) {
      double percent = totalDays > 0 ? count / totalDays : 0;
      circles.add(
        CircularPercentIndicator(
          radius: 70,
          lineWidth: 15,
          animation: true,
          startAngle: startPercent * 360,
          percent: percent,
          circularStrokeCap: CircularStrokeCap.butt,
          progressColor: _colorForMood(mood),
          backgroundColor: Colors.transparent,
        ),
      );
      startPercent += percent;
    });

    return circles;
  }

  // Shimmer effect for Weekly Mood Overview
  Widget _buildWeeklyMoodShimmer(Size size) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFEEE5FF),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left Side Shimmer
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title shimmer
                  Container(
                    height: size.height * 0.05,
                    width: size.width * 0.5,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Subtitle shimmer
                  Container(
                    width: size.width * 0.4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Mood dots shimmer
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: List.generate(
                      4,
                      (index) => _buildMoodDotShimmer(size),
                    ),
                  ),
                ],
              ),
            ),

            // Right Side Circular Shimmer
            SizedBox(
              width: size.width * 0.35,
              height: size.height * 0.2,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Circular progress shimmer
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  // Center content shimmer
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 60,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Individual mood dot shimmer
  Widget _buildMoodDotShimmer(Size size) {
    return SizedBox(
      child: Row(
        children: [
          Container(
            width: size.width * 0.05,
            height: size.height * 0.04,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 50,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}
