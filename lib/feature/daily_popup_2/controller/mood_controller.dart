// lib/core/controllers/create_mood_controller.dart
import 'dart:convert';

// import 'package:flutter_esterjaku123/core/constants/urls.dart'; // unused
import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/core/constants/urls.dart';
import 'package:flutter_esterjaku123/helpers/remote/data/api_client.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../helpers/remote/data/api_checker.dart';
import '../domain/patch_create_mood_response_mode.dart';
import '../domain/post_create_mood_response_mode.dart';
import '../repositories/mood_repository_interface.dart';

class CreateMoodController extends GetxController {
  final MoodRepositoryInterface moodRepository;

  CreateMoodController({required this.moodRepository});

  final ApiClient apiClient = Get.find();

  final RxBool isLoading = false.obs;
  final Rx<CreateMoodResponseModel?> moodResponse =
      Rx<CreateMoodResponseModel?>(null);
  final RxString errorMessage = ''.obs;

  void clearError() {
    errorMessage.value = '';
  }

  void reset() {
    isLoading.value = false;
    moodResponse.value = null;
    errorMessage.value = '';
  }

  SatisfactionResponseModel? satisfactionResponseModel =
      SatisfactionResponseModel();
  bool isSatisfactionLoading = false;

  Future<void> patchSatisfaction(String satisfaction) async {
    isSatisfactionLoading = true;
    update();

    try {
      // ✅ Call repository here instead of moodResponse
      final response = await moodRepository.patchSatisfaction(moodResponse.value?.data?.moodId ?? "", satisfaction);

      if (response.statusCode == 200 || response.statusCode == 201) {
        satisfactionResponseModel = SatisfactionResponseModel.fromJson(
          response.body,
        );
        update();
      } else {
        ApiChecker.checkApi(response);
      }
    } catch (e) {
      print('Error in patchSatisfaction: $e');
    } finally {
      isSatisfactionLoading = false;
      update();
    }
  }
  Future<bool> createMood(String mood, String thoughts) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      // Create mood request
      final response = await apiClient.postData(
          Urls.mood,
          {"mood": mood, "thoughts": thoughts}
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Successfully created the mood, store today's date in SharedPreferences
        SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
        final today = DateTime.now();
        
        final todayDateString =
            "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

        await sharedPreferences.setString('moodSubmittedDate', todayDateString);

        try {
          final parsed = CreateMoodResponseModel.fromJson(response.body);
          moodResponse.value = parsed;
        } catch (e) {
          debugPrint("Error parsing CreateMoodResponseModel: $e");
        }
        update();
        return true;
      } else if (response.statusCode == 400 &&
          response.body.toString().contains('Mood already submitted for today')) {
        // If the mood is already submitted
        errorMessage.value = "Mood already submitted for today";
        update();
        return false;
      } else {
        errorMessage.value = "Something went wrong";
        update();
        return false;
      }
    } catch (e) {
      debugPrint("Error in createMood: $e");
      errorMessage.value = "Something went wrong";
      update();
      return false;
    } finally {
      isLoading.value = false;
    }
  }




  // Future<bool> createMood(String mood, String thoughts) async {
  //   isLoading.value = true;
  //   errorMessage.value = '';
  //   try {
  //     // Use repository -> ApiClient to POST { mood, thoughts }
  //     debugPrint("create mood req data: ${jsonEncode({"mood": mood, "thoughts": thoughts})}");
  //     final response = await apiClient.postData(
  //       Urls.mood,
  //       {"mood": mood, "thoughts": thoughts}
  //     );
  //     debugPrint("Create Mood Response: ${response.body}");
  //     if(response.statusCode == 400 && response.body.toString().contains('Mood already submitted for today')) {
  //       errorMessage.value = "Mood already submitted for today";
  //       update();
  //       return true;
  //     }
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       try {
  //         final parsed = CreateMoodResponseModel.fromJson(
  //           response.body,
  //         );
  //         moodResponse.value = parsed;
  //       } catch (e) {
  //         debugPrint("Error parsing CreateMoodResponseModel: $e");
  //       }
  //       update();
  //       return true;
  //     } else {
  //       errorMessage.value = "Mood already submitted for today";
  //       update();
  //       return false;
  //     }
  //   } catch (e) {
  //     debugPrint("Error in createMood: $e");
  //     errorMessage.value = "Something went wrong";
  //     update();
  //     return false;
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  Future<bool> satisfactionLevel(
    String moodId, {
    required String satisfaction,
  }) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    isSatisfactionLoading = true;
    update();

    try {
      final response = await apiClient.patchData(
        Urls.satisfaction(moodId),
        {'satisfaction': satisfaction},
        headers: {
          'Authorization': 'Bearer ${apiClient.token}',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      debugPrint("Satisfaction Response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Store only the date portion (YYYY-MM-DD)
        final today = DateTime.now();
        final todayDateString =
            "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

        debugPrint("Today Date {auth controller} : $todayDateString ");

        await sharedPreferences.setString('IsLoggedInToday', todayDateString);

        try {
          final parsed = SatisfactionResponseModel.fromJson(
            jsonDecode(response.body),
          );
          satisfactionResponseModel = parsed;
        } catch (_) {}
        update();
        return true;
      } else {
        // Adapt http.Response to GetX Response-like for ApiChecker if needed
        // ApiChecker.checkApi(
        //   Response(
        //     statusCode: response.statusCode,
        //     body: jsonDecode(response.body),
        //     statusText: response.,
        //   ),
        // );
        return false;
      }
    } catch (e) {
      errorMessage.value = e.toString();
      debugPrint("Error in satisfactionLevel: $e");
      update();
      return false;
    } finally {
      isSatisfactionLoading = false;
      update();
    }
  }
}
