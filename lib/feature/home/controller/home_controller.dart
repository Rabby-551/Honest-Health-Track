import 'package:flutter_esterjaku123/feature/home/model/health_data_response.dart';
import 'package:get/get.dart';
import '../../../core/constants/urls.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../domain/weekly_details_response_model.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class HomeController extends GetxController {
  final ApiClient apiClient;

  HomeController({required this.apiClient});

  // Observables
  var isLoading = false.obs;
  var weeklyData = <Data>[].obs;
  var errorMessage = ''.obs;

  var healthIsLoading = false.obs;
  var healthErrorMessage = ''.obs;
  var healthData = <HealthData>[].obs; // full list from API
  var currentHealthId = ''.obs; // convenience: first item's id
  var waterGlasses = 0.obs; // convenience: first item's water
  var sleepHours = 0.obs; // convenience: first item's sleep

  /// Fetch weekly details from API
  Future<void> fetchWeeklyData() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await apiClient.getData(Urls.getWeeklyDetails);

      if (response.statusCode == 200) {
        WeeklyDetailsResponseModel result = WeeklyDetailsResponseModel.fromJson(
          response.body,
        );

        if (result.success == true && result.data != null) {
          weeklyData.assignAll(result.data!);
        } else {
          weeklyData.clear();
          errorMessage.value = result.message ?? 'No data';
        }
      } else {
        weeklyData.clear();
        errorMessage.value = response.statusText ?? 'Failed to fetch data';
      }
    } catch (e) {
      weeklyData.clear();
      errorMessage.value = 'Exception: $e';
    } finally {
      isLoading.value = false;
    }
  }
}
