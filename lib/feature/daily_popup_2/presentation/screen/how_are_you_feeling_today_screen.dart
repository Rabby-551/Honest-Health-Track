// Updated MoodScreen with simplified approach
import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/core/constants/urls.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../helpers/remote/data/api_client.dart';
import '../../../nabber_screen.dart'; // Make sure this is the correct import
import '../../controller/mood_controller.dart';
import '../../repositories/mood_repository.dart';
import '../widget/satisfaction_widget.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  final TextEditingController _thoughtsController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  late CreateMoodController moodController;
  bool _isControllerInitialized = false;

  // Your mood list with single "mood" key
  List<Map<String, String>> moods = [
    {"mood": "😊 Happy"},
    {"mood": "❤️ Romantic"},
    {"mood": "🤩 Excited"},
    {"mood": "🤪 Weird"},
    {"mood": "🌈 Hopeful"},
    {"mood": "😴 Sleepy"},
    {"mood": "😫 Stressed"},
    {"mood": "😡 Angry"},
    {"mood": "😐 Neutral"},
    {"mood": "😢 Sad"},
    {"mood": "😌 Relaxed"},
    {"mood": "💪 Motivated"},
    {"mood": "🎨 Creative"},
    {"mood": "🤔 Thoughtful"},
    {"mood": "🪞 Reflective"},
    {"mood": "😔 Pensive"},
    {"mood": "🌙 Dreamy"},
    {"mood": "🕰️ Nostalgic"},
    {"mood": "😭 Emotional"},
    {"mood": "😰 Anxious"},
    {"mood": "😕 Confused"},
    {"mood": "😤 Frustrated"},
    {"mood": "🤡 Silly"},
    {"mood": "🧐 Curious"},
    {"mood": "🏞️ Adventurous"},
  ];

  String? selectedMood;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() async {
    try {
      final sharedPrefs = await SharedPreferences.getInstance();

      moodController = CreateMoodController(
        moodRepository: MoodRepository(
          apiClient: ApiClient(
            appBaseUrl: Urls.baseUrl,
            sharedPreferences: sharedPrefs,
          ),
          sharedPreferences: sharedPrefs,
        ),
      );
      moodController.clearError();

      if (mounted) {
        setState(() {
          _isControllerInitialized = true;
        });
      }
    } catch (e) {
      debugPrint("Error initializing controller: $e");
    }
  }

  @override
  void dispose() {
    _thoughtsController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredMoods = moods
        .where(
          (m) => (m["mood"] ?? "").toLowerCase().contains(
            _searchController.text.toLowerCase(),
          ),
        )
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Heading
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: const Center(
                    child: Text(
                      "How are you feeling today?",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Selected Mood Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C3AED),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      if (selectedMood != null)
                        Text(
                          selectedMood!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        )
                      else
                        const Text(
                          "Select Mood",
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      const Spacer(),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search here",
                    prefixIcon: const Icon(Icons.search),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                    filled: true,
                    fillColor: const Color(0xffEEE5FF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) => setState(() {}),
                ),

                const SizedBox(height: 12),

                // Mood Dropdown
                DropdownButtonFormField<String>(
                  value: selectedMood,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xffEEE5FF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                  hint: const Text("Select Mood"),
                  isExpanded: true,
                  items: filteredMoods.map((moodItem) {
                    final moodText = moodItem["mood"] ?? "Unknown";
                    return DropdownMenuItem<String>(
                      value: moodText,
                      child: Text(moodText),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedMood = value;
                    });
                  },
                ),

                const SizedBox(height: 12),

                // Thoughts Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Your thoughts",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _thoughtsController,
                        decoration: InputDecoration(
                          hintText: "How are you feeling today?",
                          contentPadding: const EdgeInsets.all(12),
                          filled: true,
                          fillColor: Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Show loading if controller not initialized
                if (!_isControllerInitialized)
                  const CircularProgressIndicator()
                else
                  Column(
                    children: [
                      // Error Message
                      Obx(
                        () => moodController.errorMessage.isNotEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Text(
                                  moodController.errorMessage.value,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              )
                            : const SizedBox(),
                      ),

                      const SizedBox(height: 8),

                      // Submit Button
                      Obx(
                        () => SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF7C3AED),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: moodController.isLoading.value
                                ? null
                                : () async {
                                    print("Selected Mood: $selectedMood");
                                    _handleSubmit();
                                  },
                            child: moodController.isLoading.value
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Text(
                                    "Submit",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleSubmit() async {
    if (!_isControllerInitialized) return;

    if (selectedMood == null) {
      Get.snackbar(
        "Please select a mood",
        "Select how you're feeling today",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      final ok = await moodController.createMood(
        selectedMood!,
        _thoughtsController.text,
      );

      if (ok) {
        Get.snackbar(
          "Success",
          "Mood recorded successfully!",
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        final moodId = moodController.moodResponse.value?.data?.moodId;
        if (moodId == null || moodId.isEmpty) {
          print('mood ****: $moodId');
          Get.snackbar(
            "Warning",
            "Unable to get mood id for satisfaction submission.",
            backgroundColor: Colors.orange,
            colorText: Colors.white,
          );
          return;
        }

        final result = await showDialog(
          context: context,
          builder: (context) =>
              SatisfactionDialog(moodId: moodId, controller: moodController),
        );
        if (result != null) {
          debugPrint("Satisfaction: $result");
          Get.offAll(() => const BottomNavBarScreen());
        }
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to save mood: ${e.toString()}",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      debugPrint("Error creating mood: $e");
    }
  }
}
