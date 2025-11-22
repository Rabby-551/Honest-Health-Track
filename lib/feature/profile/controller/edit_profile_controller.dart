import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';

import 'package:flutter_esterjaku123/core/constants/urls.dart';
import 'package:flutter_esterjaku123/helpers/remote/data/api_client.dart';
import 'profile_controller.dart';

class EditProfileController extends GetxController {
  final ApiClient apiClient = Get.find<ApiClient>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final RxBool isLoading = false.obs;

  File? profileImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      profileImage = File(pickedFile.path);
      update();
    }
  }

  Future<void> updateProfile(BuildContext context) async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final token = apiClient.token;
      if (token.isEmpty) {
        throw Exception('Authentication token is missing');
      }

      // First update profile data using ApiClient
      await _updateProfileData(token);

      // Then upload image if selected (separate call)
      if (profileImage != null && await profileImage!.exists()) {
        await _uploadProfileImage(token);
      }
      Navigator.of(context).pop();

      // Get.snackbar(
      //   'Success',
      //   'Profile updated successfully',
      //   backgroundColor: Colors.green,
      //   colorText: Colors.white,
      //   duration: const Duration(seconds: 3),
      // );

      // Refresh profile data
      await Get.find<ProfileController>().fetchProfile();

      // Navigate back to profile screen
      Get.back();
    } catch (e) {
      print('Error updating profile: ${e.toString()}');
      // Get.snackbar(
      //   'Error',
      //   e.toString(),
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      //   duration: const Duration(seconds: 3),
      // );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _updateProfileData(String token) async {
    final Map<String, dynamic> requestData = {
      'name': nameController.text.trim(),
    };

    final dob = dobController.text.trim();
    if (dob.isNotEmpty) {
      requestData['dob'] = dob;
    }

    final response = await apiClient.patchData(
      Urls.updateProfile,
      requestData,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      Map<String, dynamic> errorData;
      if (response.body is String) {
        errorData = jsonDecode(response.body);

        print('Error response body: ${response.body}');
      } else {
        errorData = response.body;
      }

      final errorMessage =
          errorData['message']?.toString() ??
          errorData['error']?.toString() ??
          'Failed to update profile data';
      throw Exception(errorMessage);
    }
  }

  Future<void> _uploadProfileImage(String token) async {
    MultipartBody multipartBody = MultipartBody(
      'avatar',
      XFile(profileImage!.path),
    );
    final response = await apiClient.patchMultipartData(
      Urls.updateProfile,
      {},
      multipartBody,
    );

    dynamic responseData;
    if (response.body is String) {
      responseData = jsonDecode(response.body);
    } else {
      responseData = response.body;
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      final errorMessage =
          responseData['message']?.toString() ??
          'Failed to upload profile image';
      throw Exception(errorMessage);
    }
  }

  @override
  void onInit() {
    super.onInit();
    _initializeProfileData();
  }

  Future<void> _initializeProfileData() async {
    try {
      final profileController = Get.find<ProfileController>();
      final profileData = profileController.profileModel?.data;

      if (profileData == null) return;

      // Set name
      nameController.text = profileData.name?.trim() ?? '';

      // Parse and set date of birth
      final rawDob = profileData.dob?.trim();
      if (rawDob?.isNotEmpty ?? false) {
        try {
          final parsedDate = DateTime.tryParse(rawDob!);
          if (parsedDate != null) {
            dobController.text = parsedDate.toIso8601String().split('T')[0];
          } else {
            dobController.text = rawDob;
          }
        } catch (e) {
          dobController.text = rawDob!;
        }
      }
    } catch (e) {
      debugPrint('Error initializing profile data: $e');
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    dobController.dispose();
    super.onClose();
  }
}
