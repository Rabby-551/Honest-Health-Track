import 'package:get/get.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../../../core/constants/urls.dart';
import '../domain/monthly_details_response_model.dart';

class SatisfactionLevelController extends GetxController {
  final ApiClient apiClient;

  SatisfactionLevelController({required this.apiClient});

  var isLoading = true.obs;

  // Counts for the graph
  var satisfactionCounts = SatisfactionCounts().obs;

  @override
  void onInit() {
    super.onInit();
    fetchSatisfaction();
  }

  Future<void> fetchSatisfaction() async {
    try {
      isLoading(true);
      final response = await apiClient.getData(Urls.monthlyInsights);

      if (response.statusCode == 200) {
        final dataMap = response.body is Map<String, dynamic>
            ? response.body
            : Map<String, dynamic>.from(response.body);

        final monthlyData = MonthlyDetailsResponseModel.fromJson(dataMap);

        final list = monthlyData.data?.satisfaction ?? [];

        // Map list to counts
        final counts = SatisfactionCounts();
        for (var s in list) {
          switch (s.name) {
            case "Very good":
              counts.veryGood = s.days ?? 0;
              break;
            case "Good":
              counts.good = s.days ?? 0;
              break;
            case "Not so good":
              counts.average = s.days ?? 0;
              break;
            case "Not good at all":
              counts.poor = s.days ?? 0;
              break;
          }
        }

        satisfactionCounts.value = counts;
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

class SatisfactionCounts {
  int? veryGood = 0;
  int? good = 0;
  int? average = 0;
  int? poor = 0;
}
