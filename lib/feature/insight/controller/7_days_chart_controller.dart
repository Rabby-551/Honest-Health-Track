// Controller
import 'package:get/get.dart';
import '../../../core/constants/urls.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../../home/domain/get_7_days_details_response_model.dart';

class SevenDaysChartController extends GetxController {
  final ApiClient apiClient;

  SevenDaysChartController({required this.apiClient});

  var isLoading = false.obs;
  var isTodayMoodSubmitted = false.obs;
  var errorMessage = ''.obs;
  var weeklyData = <Data>[].obs;


  /// Fetch 7-day mood data
  Future<void> fetchWeeklyData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await apiClient.getData(Urls.daysInsights);

      if (response != null && response.statusCode == 200) {
        // Check if response.body is Map or String
        final Map<String, dynamic> jsonData = response.body is String
            ? Map<String, dynamic>.from(await response.body) // fallback
            : Map<String, dynamic>.from(response.body);

        final result = Get7DaysDetailsResponseModel.fromJson(jsonData);

        if (result.success) {
          weeklyData.value = result.data;
        } else {
          errorMessage.value = result.message;
        }
      } else {
        errorMessage.value = 'Failed to fetch data';
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

}