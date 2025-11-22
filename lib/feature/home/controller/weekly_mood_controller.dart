import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_esterjaku123/core/constants/urls.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../../helpers/remote/data/api_client.dart';
import '../domain/weekly_details_response_model.dart';

class WeeklyController extends GetxController {
  final ApiClient apiClient;

  WeeklyController({required this.apiClient});

  var isLoading = false.obs;
  var weeklyData = <Data>[].obs; // <-- use Data from your model
  var errorMessage = "".obs;

  /// Fetch weekly mood data
  Future<void> fetchWeeklyData() async {
    try {
      isLoading.value = true;

      final response = await apiClient.getData('/mood/weekly');

      if (response.statusCode == 200) {
        final result = WeeklyDetailsResponseModel.fromJson(response.body);
        if (result.success == true &&
            result.data != null &&
            result.data!.isNotEmpty) {
          weeklyData.assignAll(result.data!); // assign Data list
        } else {
          weeklyData.clear();
          errorMessage.value = "No weekly data available";
        }
      } else {
        weeklyData.clear();
        errorMessage.value = "API Error: ${response.statusCode}";
        if (kDebugMode) {
          print("API Error: ${response.statusCode} - ${response.statusText}");
        }
      }
    } catch (e) {
      weeklyData.clear();
      errorMessage.value = "Exception: $e";
      if (kDebugMode) print("Exception in fetchWeeklyData: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
