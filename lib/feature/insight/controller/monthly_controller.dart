import 'package:get/get.dart';
import '../../../core/constants/urls.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../domain/monthly_details_response_model.dart';

class MonthlyInsightsController extends GetxController {
  final ApiClient apiClient;

  MonthlyInsightsController({required this.apiClient});

  var isLoading = true.obs;
  var monthlyData = MonthlyDetailsResponseModel().obs;

  @override
  void onInit() {
    super.onInit();
    fetchMonthlyInsights();
  }

  Future<void> fetchMonthlyInsights() async {
    try {
      isLoading(true);
      final response = await apiClient.getData(Urls.monthlyInsights);

      if (response.statusCode == 200) {
        final dataMap = response.body is Map<String, dynamic>
            ? response.body
            : Map<String, dynamic>.from(response.body);
        monthlyData.value = MonthlyDetailsResponseModel.fromJson(dataMap);
      } else {
        print("Error: ${response.statusText}");
      }
    } catch (e) {
      print("Exception: $e");
    } finally {
      isLoading(false);
    }
  }
}
