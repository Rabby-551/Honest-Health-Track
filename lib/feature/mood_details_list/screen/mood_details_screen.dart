import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/core/theme/app_colors.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../controller/mood_details_list_controller.dart';

class MoodDetailsScreen extends StatelessWidget {
  final String moodId;
  MoodDetailsScreen({super.key, required this.moodId});

  final MoodDetailsListController _c = Get.put<MoodDetailsListController>(
    MoodDetailsListController(),
  );

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    // Trigger fetch once after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_c.details.value == null || _c.details.value!.id != moodId) {
        _c.fetchMoodDetails(moodId);
      }
    });

    return Scaffold(
      extendBodyBehindAppBar: true, // ✅ makes background go behind AppBar too
      appBar: AppBar(
        backgroundColor: Colors.transparent, // transparent appbar
        elevation: 0,
      ),
      body: Container(
        height: size.height,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/image/backgropund_image.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Obx(() {
              final isLoading = _c.isLoading.value;
              final error = _c.errorMessage.value;
              final d = _c.details.value;

              if (isLoading) {
                return _buildMoodDetailsShimmer(size);
              }
              if (error.isNotEmpty) {
                return Center(child: Text(error));
              }
              if (d == null) {
                return const Center(child: Text('No data'));
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Date
                  Column(
                    children: [
                      Text(
                        _formatDate(d.date),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        d.title.isNotEmpty ? d.title : "Mood Details",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.iconcolor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.detailsType?.type.isNotEmpty == true
                              ? d.detailsType!.type
                              : d.mood,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),

                        const Text(
                          "Hydration and Sleep Intake:",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _InfoCard(
                                icon: Icons.water_drop,
                                title: "Water",
                                value:
                                    "${d.water?.glasses ?? d.waterGlasses} Glass",
                                status: d.water?.note.isNotEmpty == true
                                    ? d.water!.note
                                    : (d.satisfaction.isNotEmpty
                                          ? d.satisfaction
                                          : ""),
                                statusColor: _statusColor(
                                  d.water?.note ?? d.satisfaction,
                                ),
                                image: '',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _InfoCard(
                                icon: Icons.nights_stay_outlined,
                                title: "Sleep",
                                value:
                                    "${d.sleep?.hours ?? d.sleepHours} Hours",
                                status: d.sleep?.note.isNotEmpty == true
                                    ? d.sleep!.note
                                    : "",
                                statusColor: _statusColor(d.sleep?.note ?? ''),
                                image: '',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Text(
                          d.thoughts.isNotEmpty ? d.thoughts : "",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Text(
                              "Satisfaction Level: ",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 18,
                              ),
                            ),
                            const Icon(
                              Icons.bar_chart,
                              color: AppColors.primarybutton,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              d.satisfaction.isNotEmpty
                                  ? "(${d.satisfaction})"
                                  : "",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        if ((d.detailsType?.svg ?? '').isNotEmpty)
                          Center(
                            child: Image.network(
                              d.detailsType!.svg,
                              height: size.width * 0.6,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const SizedBox(),
                            ),
                          ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Motivation:",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                d.motivation,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  // Shimmer effect for Mood Details Screen
  Widget _buildMoodDetailsShimmer(Size size) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Date shimmer
          Column(
            children: [
              Container(
                width: 200,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 180,
                height: 28,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Main content container shimmer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.iconcolor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mood type shimmer
                Container(
                  width: 150,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),

                // Section title shimmer
                Container(
                  width: 200,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),

                // Water and Sleep cards shimmer
                Row(
                  children: [
                    Expanded(
                      child: _buildInfoCardShimmer(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInfoCardShimmer(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Thoughts shimmer
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 100,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Satisfaction level shimmer
                Row(
                  children: [
                    Container(
                      width: 120,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 60,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Image placeholder shimmer
                Container(
                  width: size.width * 0.6,
                  height: size.width * 0.6,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 16),

                // Motivation card shimmer
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 80,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 200,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Shimmer for info cards (Water/Sleep)
  Widget _buildInfoCardShimmer() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Icon and title row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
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
          const SizedBox(height: 8),
          // Value
          Container(
            width: 80,
            height: 14,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          // Status
          Container(
            width: 60,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String status;
  final Color statusColor;
  final String image;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.status,
    required this.statusColor,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.blue, size: 24),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime? date) {
  if (date == null) return '';
  // Simple date format: e.g., Mon, Aug 4, 2025
  final d = date;
  final months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final w = weekdays[d.weekday - 1];
  final m = months[d.month - 1];
  return '$w, $m ${d.day}, ${d.year}';
}

Color _statusColor(String note) {
  final n = note.toLowerCase();
  if (n.contains('good') || n.contains('very good')) return Colors.green;
  if (n.contains('bad') || n.contains('poor')) return Colors.red;
  if (n.contains('average') || n.contains('okay')) return Colors.orange;
  return Colors.blueGrey;
}