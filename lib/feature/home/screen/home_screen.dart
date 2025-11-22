import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/feature/home/controller/home_water_sleep_controller.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../../../core/constants/urls.dart';
import '../../notification/presentation/screen/notification_screen.dart';
import '../../profile/controller/profile_controller.dart';
import '../controller/weekly_avarage_controller.dart';
import '../controller/weekly_mood_controller.dart';
import '../widgets/weekly_mood_overview_widget.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final int maxGlasses = 8;
  final int maxSleepHours = 8;
  WeeklyController? weeklyController;
  WeeklyAverageController? weeklyAverageController;
  ProfileController? profileController;

  bool isControllerReady = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    initializeControllers();
  }

  String getDayName(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "-";
    try {
      DateTime date = DateTime.parse(dateString);
      return DateFormat('E').format(date); // → Mon, Tue, Wed...
    } catch (e) {
      return "-";
    }
  }

  String getDayNumber(String? dateString) {
    if (dateString == null || dateString.isEmpty) return "";
    try {
      DateTime date = DateTime.parse(dateString);
      return DateFormat('d').format(date); // → 1, 2, 3...
    } catch (e) {
      return "";
    }
  }

  Future<void> initializeControllers() async {
    setState(() {
      _isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final apiClient = ApiClient(
      appBaseUrl: Urls.baseUrl,
      sharedPreferences: prefs,
    );

    if (!mounted) return;

    setState(() {
      isControllerReady = true;
    });

    // 2. Then load weekly mood data
    weeklyController = Get.put(WeeklyController(apiClient: apiClient));
    await weeklyController?.fetchWeeklyData();

    // 3. Load weekly averages
    weeklyAverageController = Get.put(
      WeeklyAverageController(apiClient: apiClient),
    );
    await weeklyAverageController?.fetchWeeklyAverage();

    // Simulate loading delay for better shimmer effect
    await Future.delayed(const Duration(milliseconds: 500));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    final waterSleepController = Get.put(HomeWaterSleepController());

    Get.put(ProfileController()).fetchProfile();
    if (!isControllerReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Section with Shimmer
              _isLoading
                  ? _buildProfileShimmer()
                  : GetBuilder<ProfileController>(
                      builder: (controller) {
                        if (controller == null) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final user = controller.profileModel?.data;
                        if (user == null) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                // Profile Picture
                                (user.avatar?.url?.isNotEmpty ?? false)
                                    ? CircleAvatar(
                                        radius: 20,
                                        backgroundImage: NetworkImage(
                                          user.avatar!.url ?? '',
                                        ),
                                      )
                                    : const CircleAvatar(
                                        radius: 20,
                                        backgroundImage: AssetImage(
                                          "assets/image/profile.png",
                                        ),
                                      ),
                                const SizedBox(width: 8),
                                // User Name
                                Text(
                                  user.name ?? "User Name",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Get.to(() => NotificationScreen());
                                  },
                                  child: const Icon(
                                    Icons.notifications_outlined,
                                    size: 28,
                                    color: Colors.black87,
                                  ),
                                ),
                                Positioned(
                                  right: -2,
                                  top: -2,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Text(
                                      "",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),

              const SizedBox(height: 20),

              // --- Week Calendar + Mood with Shimmer
              _isLoading
                  ? _buildWeeklyCalendarShimmer(size)
                  : Obx(() {
                      if (weeklyController?.isLoading.value ?? true) {
                        return _buildWeeklyCalendarShimmer(size);
                      }

                      if ((weeklyController?.weeklyData.isEmpty ?? true)) {
                        return Center(
                          child: Text(
                            weeklyController?.errorMessage.value.isNotEmpty ==
                                    true
                                ? weeklyController!.errorMessage.value
                                : "No weekly data available",
                          ),
                        );
                      }

                      return SizedBox(
                        height: size.height * 0.17,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: weeklyController?.weeklyData.length ?? 0,
                          itemBuilder: (context, index) {
                            final dayData = weeklyController?.weeklyData[index];
                            if (dayData == null) return const SizedBox();

                            return Container(
                              margin: EdgeInsets.only(right: size.width * 0.03),
                              width: size.width * 0.15,
                              child: Column(
                                children: [
                                  Container(
                                    height: size.height * 0.1,
                                    width: size.width * 0.15,
                                    padding: EdgeInsets.all(size.width * 0.02),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.deepPurple.withOpacity(0.8),
                                          Colors.deepPurple.withOpacity(0.5),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          getDayName(
                                            dayData.date,
                                          ), // Sun, Mon, Tue
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          getDayNumber(dayData.date), // 1, 2, 3
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Slice emoji only
                                  Text(
                                    (dayData.mood != null &&
                                            dayData.mood!.isNotEmpty)
                                        ? dayData.mood!.characters.first
                                        : "",
                                    style: TextStyle(
                                      fontSize: size.width * 0.07,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    }),


              // --- Daily Checking Title with Shimmer
              _isLoading
                  ? _buildTitleShimmer()
                  : const Text(
                      "Daily Checking",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
              const SizedBox(height: 16),

              // --- Daily Cards with Shimmer
              _isLoading
                  ? _buildDailyCardsShimmer()
                  : Obx(() {
                      return Row(
                        children: [
                          Expanded(
                            child: _buildDailyCard(
                              title: "Water",
                              value: waterSleepController.waterGlasses.value
                                  .toString(),
                              total: maxGlasses,
                              icon: "💧",
                              color: Colors.deepPurple,
                              onIncrement: () async {
                                waterSleepController.incrementWater();
                              },
                              onDecrement: () async {
                                if(waterSleepController.waterGlasses.value <= 0) {
                                  return;
                                }
                                waterSleepController.decrementWater();
                              },
                              count: 'Glass',
                            ),
                          ),
                          const SizedBox(width: 16),


                          Expanded(
                            child: _buildDailyCard(
                              title: "Sleep",
                              value: waterSleepController.sleepHours.value.toString(),
                              total: maxSleepHours,
                              icon: "😴",
                              count: 'Hour',
                              color: Colors.purpleAccent,
                              onIncrement: () {
                                if(waterSleepController.sleepHours.value >= 8) {
                                  return;
                                }
                                  waterSleepController.incrementSleep();
                              },
                              onDecrement: () {
                                if(waterSleepController.sleepHours.value <= 0) {
                                  return;
                                }
                                waterSleepController.decrementSleep();
                              },
                            ),
                          ),
                        ],
                      );
                    }),
              const SizedBox(height: 20),

              // --- Weekly Mood Overview with Shimmer
              _isLoading ? _buildWeeklyMoodShimmer() : WeeklyMoodOverview(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDailyCard({
    required String title,
    required String count,
    required String value,
    required int total,
    required String icon,
    required Color color,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
  }) {
    double progress = double.parse(value) / total;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepPurple.withOpacity(0.8),
            Colors.deepPurple.withOpacity(0.5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            "$icon $title",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          CircularPercentIndicator(
            radius: 60,
            lineWidth: 10,
            percent: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.white24,
            center: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "$value/$total",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  count,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            progressColor: color,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: progress == 0 ? null : onDecrement,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              IconButton(
                onPressed: progress == 1 ? null : onIncrement,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Shimmer Widgets
  Widget _buildProfileShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 20, backgroundColor: Colors.white),
              const SizedBox(width: 8),
              Container(
                width: 120,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyCalendarShimmer(Size size) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: SizedBox(
        height: size.height * 0.17,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 7,
          itemBuilder: (context, index) {
            return Container(
              margin: EdgeInsets.only(right: size.width * 0.03),
              width: size.width * 0.15,
              child: Column(
                children: [
                  Container(
                    height: size.height * 0.1,
                    width: size.width * 0.15,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: size.width * 0.07,
                    height: size.width * 0.07,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTitleShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: 150,
        height: 24,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildDailyCardsShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              height: 220,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              height: 220,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyMoodShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: double.infinity,
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
