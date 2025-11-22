

import 'package:flutter_esterjaku123/core/constants/urls.dart';
import 'package:flutter_esterjaku123/helpers/remote/data/api_client.dart';
import 'package:get/get.dart';

import '../models/profile_model.dart';

class ProfileController extends GetxController {


  final ApiClient apiClient = Get.find();

  ProfileModel? profileModel;
  bool isLoading = false;



  Future<void> fetchProfile() async {
    isLoading = true;
    update();

    final response = await apiClient.getData(
      Urls.getProfile,
      headers: {'Authorization': 'Bearer ${apiClient.token}'},
    );

    if (response.statusCode == 200) {
      print("Response ${response.body}");
      profileModel = ProfileModel.fromJson((response.body));
    } else {
      Get.snackbar('Error', 'Failed to fetch profile');
    }

    isLoading = false;
    update();
  }
}
