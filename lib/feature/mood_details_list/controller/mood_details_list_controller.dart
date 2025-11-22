// lib/feature/mood_details_list/controller/mood_details_list_controller.dart
import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/urls.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../modes/mode_list_model.dart';
import '../modes/mode_details_list_mdoel.dart';

class MoodDetailsListController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<MoodItem> items = <MoodItem>[].obs;
  final Rx<MoodDetails?> details = Rx<MoodDetails?>(null);

  late ApiClient _api;

  @override
  void onInit() {
    super.onInit();
    _initApi().then((_) => fetchMoods());
  }

  Future<void> _initApi() async {
    final sp = await SharedPreferences.getInstance();
    _api = ApiClient(appBaseUrl: Urls.baseUrl, sharedPreferences: sp);
  }

  Future<void> fetchMoods() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await _api.getData(
        Urls.moodList,
        headers: {
          'Authorization': 'Bearer ${_api.token}',
          'Accept': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        // Handle the response properly
        dynamic responseBody;

        // Check if body is already a Map or needs parsing
        if (res.body is String) {
          responseBody = jsonDecode(res.body as String);
        } else {
          responseBody = res.body;
        }

        // Ensure it's a Map before processing
        if (responseBody is Map<String, dynamic>) {
          final parsed = ModeListModel.fromJson(responseBody);
          items.assignAll(parsed.data);
        } else {
          throw FormatException('Expected Map<String, dynamic> but got ${responseBody.runtimeType}');
        }
      } else {
        errorMessage.value = 'Failed to load moods: ${res.statusCode}';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print('Error fetching moods: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchMoodDetails(String moodId) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final res = await _api.getData(
        Urls.moodDetails(moodId),
        headers: {
          'Authorization': 'Bearer ${_api.token}',
          'Accept': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        // Handle the response properly
        dynamic responseBody;

        if (res.body is String) {
          responseBody = jsonDecode(res.body as String);
        } else {
          responseBody = res.body;
        }

        // Ensure it's a Map before processing
        if (responseBody is Map<String, dynamic>) {
          final parsed = ModeDetailsListModel.fromJson(responseBody);
          details.value = parsed.data;
        } else {
          throw FormatException('Expected Map<String, dynamic> but got ${responseBody.runtimeType}');
        }
      } else {
        errorMessage.value = 'Failed to load mood details: ${res.statusCode}';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print('Error fetching mood details: $e');
    } finally {
      isLoading.value = false;
    }
  }
}