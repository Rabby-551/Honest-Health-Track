import 'package:flutter_esterjaku123/feature/home/model/health_data_response.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/urls.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../../../utils/app_constants.dart';
import '../domain/weekly_avarage_details_reswponse_model.dart';
import 'dart:convert';

class WeeklyAverageController extends GetxController {
  final ApiClient apiClient;

  WeeklyAverageController({required this.apiClient});

  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var weeklyAverage = Rxn<WeeklyAverageDetailsResponseModel>();
  // Health data (water & sleep) state
  var healthIsLoading = false.obs;
  var healthErrorMessage = ''.obs;
  var healthData = <HealthData>[].obs; // full list from API
  var currentHealthId = ''.obs; // convenience: first item's id
  var waterGlasses = 0.obs; // convenience: first item's water
  var sleepHours = 0.obs; // convenience: first item's sleep

  Future<void> fetchWeeklyAverage() async {
    isLoading.value = true;
    try {
      errorMessage.value = '';
      final response = await apiClient.getData(Urls.getWeeklySAverage);

      print(response.body);
      SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
      String? token = sharedPreferences.getString(AppConstants.token);


      if (response.statusCode == 200) {
        // Handle response.body being String or Map
        Map<String, dynamic> jsonData;
        if (response.body is String) {
          jsonData = json.decode(response.body);
        } else if (response.body is Map<String, dynamic>) {
          jsonData = response.body;
        } else {
          throw "Invalid response type: ${response.body.runtimeType}";
        }

        weeklyAverage.value = WeeklyAverageDetailsResponseModel.fromJson(
          jsonData,
        );
      } else {
        errorMessage.value =
            'Failed to fetch data: ${response?.statusCode ?? 'Unknown error'}';
      }
    } catch (e) {
      errorMessage.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

}
