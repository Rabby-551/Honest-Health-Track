import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/core/constants/urls.dart';
import 'package:get/get.dart';
import 'package:flutter_esterjaku123/helpers/remote/data/api_client.dart';

import 'dart:convert';

class ChangePasswordController extends GetxController {
  final ApiClient apiClient = Get.find<ApiClient>();
  final formKey = GlobalKey<FormState>();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  var isLoading = false.obs;

  Future<void> changePassword() async {
    if (!formKey.currentState!.validate()) return;

    if (newPasswordController.text != confirmPasswordController.text) {
      Get.snackbar(
        'Error',
        'New password and confirm password do not match',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isLoading.value = true;

      // Prepare the request body
      final body = {
        "currentPassword": currentPasswordController.text,
        "newPassword": newPasswordController.text,
        "confirmPassword": confirmPasswordController.text,
      };

      // Make the API call using ApiClient's postData method
      final response = await apiClient.postData(
        Urls.changePassword, // Replace with your actual endpoint
        body,
      );

      if (response.statusCode == 200) {
        print("Response: ${response.body}");
        Get.back();
      } else {
        final error = response.body["message"] ?? "Failed to change password";
        Get.snackbar(
          'Error',
          error,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
