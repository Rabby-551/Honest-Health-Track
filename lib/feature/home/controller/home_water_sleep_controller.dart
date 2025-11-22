import 'package:flutter/cupertino.dart';
import 'package:flutter_esterjaku123/core/constants/urls.dart';
import 'package:flutter_esterjaku123/helpers/remote/data/api_client.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class HomeWaterSleepController extends GetxController {
  HomeWaterSleepController() {
    fetchHealthData();


  }

  final ApiClient apiClient = Get.find();

  // Variables to store API data
  var isLoading = false.obs;
  var errorMessage = ''.obs;
  final int maxSleepHours = 8;
  final int maxWaterGlasses = 8;
  var waterGlasses = 0.obs;
  var sleepHours = 0.obs;
  var moodId = "".obs;

  var waterNote = 0.obs;
  var sleepNote = 0.obs;

  Future<void> fetchHealthData() async {
    print("fetchHealthData");
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await apiClient.getData(
        Urls.getGlassSleep,
        headers: {'Authorization': 'Bearer ${apiClient.token}'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> map = response.body;

        if (map['success'] == true && map['data'] != null) {
          var data = map['data'];
          waterGlasses.value = (data['waterGlasses'] ?? 0);
          sleepHours.value = data['sleepHours'] ?? 0;
          moodId.value = data['_id'] ?? "";
          waterGlasses.value = waterGlasses.value.clamp(0, maxWaterGlasses);
          sleepHours.value = sleepHours.value.clamp(0, maxSleepHours);
          // Parse mood class data

          print(
            "Fetched data - Water: ${waterGlasses.value}, Sleep: ${sleepHours.value}, ID: ${moodId.value}",
          );
          print(
            "Mood class - Water: ${waterNote.value}, Sleep: ${sleepNote.value}",
          );
          update();
        } else {
          errorMessage.value = 'Invalid data format from API';
        }
      } else {
        errorMessage.value =
            'Failed to fetch data (status ${response.statusCode})';
      }
    } catch (e) {
      errorMessage.value = 'Error fetching health data: $e';
      print("Error in fetchHealthData: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void incrementWater() async{

    if(waterGlasses.value == maxWaterGlasses) return;
    waterGlasses.value++;
    await updateWaterSleep(moodId: moodId.value, waterGlasses: waterGlasses.value, sleepHours: sleepHours.value);
    update();
  }

  void decrementWater() async{
    if(waterGlasses.value == 0) return;
    waterGlasses.value--;
    await updateWaterSleep(moodId: moodId.value, waterGlasses: waterGlasses.value, sleepHours: sleepHours.value);
    update();
  }

  void incrementSleep() async{
    if(sleepHours.value == maxSleepHours) return;
    sleepHours.value++;
    await updateWaterSleep(moodId: moodId.value, waterGlasses: waterGlasses.value, sleepHours: sleepHours.value);

    update();
  }

  void decrementSleep() async{
    if(sleepHours.value == 0) return;
    sleepHours.value--;
    await updateWaterSleep(moodId: moodId.value, waterGlasses: waterGlasses.value, sleepHours: sleepHours.value);
    update();
  }

  Future<bool> updateWaterSleep({
    required String moodId,
    required int waterGlasses,
    required num sleepHours,
  }) async {
    debugPrint("UpdateWaterSleep params >>  [moodId: $moodId], [waterGlasses: $waterGlasses], [sleepHours: $sleepHours],");
    try {
      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${apiClient.token}',
      };

      // Decide which value to send based on the provided key
      print("moodId: $moodId");

      var response = apiClient.patchData(
        Urls.updateWaterOrSleep(moodId),
        {
          "waterGlasses": waterGlasses,
          "sleepHours": sleepHours,
        },
        headers: {
          'Authorization': 'Bearer ${apiClient.token}',
          'Content-Type': 'application/json',
        },

      );

    // var responseBody2= json.encode(requestBody);
    //   request.headers.addAll(headers);
    //
    //   http.StreamedResponse response = await request.send();
    //
    //   if (response.statusCode == 200) {
    //     final responseBody = await response.stream.bytesToString();
    //     print("Update successful: $responseBody");

        // ✅ return true when success
      //   return true;
      // } else {
      //   print("Update failed: ${response.reasonPhrase}");
      //   errorMessage.value =
      //       'Failed to update data (status ${response.statusCode})';
      //   return false; // ❌ failed
      // }
      return true;
    } catch (e) {
      print("Error in updateWaterSleep: $e");
      errorMessage.value = 'Error updating data: $e';
      return false; // ❌ failed
    }
  }
}
