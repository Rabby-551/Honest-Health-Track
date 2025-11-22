import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import '../controller/monthly_controller.dart';

class MonthlyInsightsWidget extends StatelessWidget {
  const MonthlyInsightsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final MonthlyInsightsController controller = Get.put(
      MonthlyInsightsController(apiClient: Get.find()),
    );

    return Obx(() {
      if (controller.isLoading.value) {
        return _buildMonthlyInsightsShimmer();
      }

      final moodCounts = controller.monthlyData.value.data?.moodCounts;

      if (moodCounts == null || moodCounts.isEmpty) {
        return const Text("No monthly insights available");
      }

      final dataMap = moodCounts.moods.map(
        (key, value) => MapEntry(key, value / moodCounts.total),
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Monthly Insights",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: CustomPaint(
              painter: CircularInsightsPainter(dataMap),
              child: Center(child: Text('')),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: dataMap.entries.map((entry) {
              return moodDot(entry.key, _colorForMood(entry.key));
            }).toList(),
          ),
        ],
      );
    });
  }

  // Shimmer effect for Monthly Insights
  Widget _buildMonthlyInsightsShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title shimmer
          Container(
            width: 150,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 16),
          // Circular chart shimmer
          SizedBox(
            height: 220,
            child: Center(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Mood dots shimmer
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: List.generate(4, (index) => _buildMoodDotShimmer()),
          ),
        ],
      ),
    );
  }

  // Individual mood dot shimmer
  Widget _buildMoodDotShimmer() {
    return SizedBox(
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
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
    );
  }
}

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

Color _colorForMood(String mood) {
  if (mood.contains("Happy")) return Colors.yellow;
  if (mood.contains("Romantic")) return Colors.pinkAccent;
  if (mood.contains("Excited")) return Colors.orangeAccent;
  if (mood.contains("Weird")) return Colors.deepPurpleAccent;
  if (mood.contains("Hopeful")) return Colors.lightBlueAccent;
  if (mood.contains("Sleepy")) return Colors.indigo;
  if (mood.contains("Stressed")) return Colors.brown;
  if (mood.contains("Angry")) return Colors.redAccent;
  if (mood.contains("Neutral")) return Colors.grey;
  if (mood.contains("Sad")) return Colors.blue;
  if (mood.contains("Relaxed")) return Colors.teal;
  if (mood.contains("Motivated")) return Colors.green;
  if (mood.contains("Creative")) return Colors.purple;
  if (mood.contains("Thoughtful")) return Colors.cyan;
  if (mood.contains("Reflective")) return Colors.deepOrangeAccent;
  if (mood.contains("Pensive")) return Colors.blueGrey;
  if (mood.contains("Dreamy")) return Colors.indigoAccent;
  if (mood.contains("Nostalgic")) return Colors.amber;
  if (mood.contains("Emotional")) return Colors.red.shade200;
  if (mood.contains("Anxious")) return Colors.deepOrange;
  if (mood.contains("Confused")) return Colors.lime;
  if (mood.contains("Frustrated")) return Colors.red.shade700;
  if (mood.contains("Silly")) return Colors.pink;
  if (mood.contains("Curious")) return Colors.lightGreen;
  if (mood.contains("Adventurous")) return Colors.blueAccent;

  // default fallback
  return Colors.orange;
}

class CircularInsightsPainter extends CustomPainter {
  final Map<String, double> data;
  CircularInsightsPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 4;

    double startAngle = -90 * (3.1415926535 / 180);

    data.forEach((mood, value) {
      final sweepAngle = value * 360 * (3.1415926535 / 180);

      final paint = Paint()
        ..color = _colorForMood(mood)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    });
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
