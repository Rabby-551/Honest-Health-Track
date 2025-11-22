import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/feature/auth/presentation/screen/login_screen.dart';
import 'package:flutter_esterjaku123/feature/auth/presentation/screen/reset_password_screen.dart';
import 'package:flutter_esterjaku123/feature/home/screen/home_screen.dart';
import 'package:flutter_esterjaku123/feature/nabber_screen.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/remote/data/api_checker.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../../../utils/app_constants.dart';
import '../../daily_popup_2/domain/specific_mood_date_response_model.dart';
import '../../daily_popup_2/presentation/screen/how_are_you_feeling_today_screen.dart';
import '../../insight/controller/7_days_chart_controller.dart';
import '../domain/login_response_model.dart';
import '../domain/register_response_model.dart';
import '../presentation/screen/otp_screen.dart';
import '../services/auth_service_interface.dart';

class AuthController extends GetxController implements GetxService {
  final AuthServiceInterface authServiceInterface;
  final SevenDaysChartController sevenDaysChartController;
  // final StripeService  service;
  AuthController({required this.authServiceInterface, required this.sevenDaysChartController});

  var isTodayMoodSubmitted = false.obs;

  bool isLoading = false;
  bool _acceptTerms = false;

  bool get isLoadings => isLoadings;

  bool get acceptTerms => _acceptTerms;
  final String _mobileNumber = '';

  String get mobileNumber => _mobileNumber;
  XFile? _pickedProfileFile;

  XFile? get pickedProfileFile => _pickedProfileFile;
  XFile identityImage = XFile('');
  List<XFile> identityImages = [];
  List<MultipartBody> multipartList = [];
  String countryDialCode = '+880';
  String email = '';

  var isUpdateProfileLoading = false.obs;

  bool isVerificationLoading = false;

  void setCountryCode(String code) {
    countryDialCode = code;
    update();
  }

  @override
  void onInit() {
    super.onInit();
    loadPaymentStatusFromLocal();
  }

  TextEditingController fNameController = TextEditingController();
  TextEditingController lNameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  TextEditingController identityNumberController = TextEditingController();

  FocusNode fNameNode = FocusNode();
  FocusNode lNameNode = FocusNode();
  FocusNode phoneNode = FocusNode();
  FocusNode passwordNode = FocusNode();
  FocusNode confirmPasswordNode = FocusNode();
  FocusNode emailNode = FocusNode();
  FocusNode addressNode = FocusNode();
  FocusNode identityNumberNode = FocusNode();

  LoginResponseModel logInResponseModel = LoginResponseModel();
  RegisterResponseModel registerResponseModel = RegisterResponseModel();

  // final GoogleSignIn _googleSignIn = GoogleSignIn();

  // UpdateUserResponseModel updateUserResponseModel = UpdateUserResponseModel();

  void addImageAndRemoveMultiParseData() {
    multipartList.clear();
    identityImages.clear();
    update();
  }

  Future<void> saveProfileImageToPrefs(XFile pickedImage, String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path_$email', pickedImage.path);
  }

  //
  // bool isPremium() {
  //   final paymentStatus = getSingleUserResponseModel?.payment?.toLowerCase() ?? 'Free';
  //   return paymentStatus == 'Premium' || paymentStatus == 'Ultimate';
  // }

  // update user profile
  void pickImage(bool bool, bool Bool) async {
    final ImagePicker picker = ImagePicker();
    final XFile? selectedImage = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (selectedImage != null) {
      _pickedProfileFile = selectedImage;
      update(); // Update UI
    }
  }

  Future<void> postUpdateProfile(
    String name,
    String email,
    String phoneNumber,
    String address,
    String? imagePath,
    String userId,
  ) async {
    isUpdateProfileLoading.value = true;

    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
        'https://backend-rafi-hzi9.onrender.com/api/v1/user/update-user',
      ),
    );

    request.fields.addAll({
      'id': userId,
      'fullName': name,
      'phoneNumber': phoneNumber,
      'address': address,
      'email': email,
    });

    if (imagePath != null) {
      request.files.add(
        await http.MultipartFile.fromPath('imageLink', imagePath),
      );
    }

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 201) {
      final resBody = await response.stream.bytesToString();
      print('✅ Profile updated: $resBody');
      isUpdateProfileLoading.value = false;
      Get.back(); // or navigate to profile screen
    } else {
      print('❌ Failed to update: ${response.reasonPhrase}');
      isUpdateProfileLoading.value = false;
    }
  }

  void removeImage(int index) {
    identityImages.removeAt(index);
    multipartList.removeAt(index);
    update();
  }

  final List<String> _identityTypeList = ['passport', 'driving_license', 'nid'];

  List<String> get identityTypeList => _identityTypeList;
  String _identityType = '';

  String get identityType => _identityType;

  void setIdentityType(String setValue) {
    _identityType = setValue;
    update();
  }

  //___________________________________LogIn Start_____________________________//
  Future<void> login(String email, String password) async {
    isLoading = true;
    update();

    try {
      SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();

      final response = await authServiceInterface.login(email, password);

      if (response != null && response.statusCode == 200) {
        final String? moodSubmittedDate = sharedPreferences.getString(
          AppConstants.moodSubmittedDate,
        );
        final today = DateTime.now();
        final todayDateString =
            "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

        await sharedPreferences.setString("IsLoggedInToday", todayDateString);

        logInResponseModel = LoginResponseModel.fromJson(response.body);

        final token = logInResponseModel.data!.accessToken!;
        final refreshToken = logInResponseModel.data!.refreshToken!;
        final userId = logInResponseModel.data!.id!;

        // Save tokens and userId as needed
        await setUserToken(token, refreshToken, userId);

        await getSpecificMood().then((onValue){
          navigateToScreen();
        });

        sharedPreferences.setBool('IsLoggedIn', true);

        // Check if the mood submission date exists and matches today's date
        navigateToScreen();
      } else {
        ApiChecker.checkApi(response!);
      }
    } catch (e) {
      print('Login error: $e');
    } finally {
      isLoading = false;
      update();
    }
  }

  void navigateToScreen() async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    final storedDateString = sharedPreferences.getString("IsLoggedInToday");
    final String? moodSubmittedDate = sharedPreferences.getString(
      AppConstants.moodSubmittedDate,
    );

    // Get today's date as a string in YYYY-MM-DD format
    final today = DateTime.now();
    final todayDateString =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    await sharedPreferences.setString("IsLoggedInToday", todayDateString);

    await sharedPreferences.setString(
      'moodSubmittedDate',
      moodSubmittedDate ?? '',
    );

    if (storedDateString == todayDateString) {
      if(isTodayMoodSubmitted.value){
        print("today mode "+isTodayMoodSubmitted.value.toString());

        Get.offAll(BottomNavBarScreen());
      }
      else {
        print("today mode 1 "+isTodayMoodSubmitted.value.toString());
        Get.offAll(MoodScreen());
      }

    }
    else {
      print("else mode ");
    // Get.offAll(MoodScreen());
    }
  }

  // Future<void> login(String email, String password) async {
  //   isLoading = true;
  //   update();
  //
  //   try {
  //     SharedPreferences sharedPreferences =
  //         await SharedPreferences.getInstance();
  //
  //     final response = await authServiceInterface.login(email, password);
  //
  //     if (response != null && response.statusCode == 200) {
  //       logInResponseModel = LoginResponseModel.fromJson(response.body);
  //
  //       final token = logInResponseModel.data!.accessToken!;
  //       final refreshToken = logInResponseModel.data!.refreshToken!;
  //       final userId = logInResponseModel.data!.id!;
  //
  //       // Save tokens and userId as needed
  //       await setUserToken(token, refreshToken, userId);
  //
  //       sharedPreferences.setBool('IsLoggedIn', true);
  //
  //       navigateToScreen();
  //     } else {
  //       ApiChecker.checkApi(response!);
  //     }
  //   } catch (e) {
  //     print('Login error: $e');
  //   } finally {
  //     isLoading = false;
  //     update();
  //   }
  // }
  //
  // void navigateToScreen() async {
  //   SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  //   final storedDateString = sharedPreferences.getString("IsLoggedInToday");
  //
  //   // Get today's date as a string in YYYY-MM-DD format
  //   final today = DateTime.now();
  //   final todayDateString =
  //       "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";
  //
  //   if (storedDateString == todayDateString) {
  //     Get.offAll(BottomNavBarScreen());
  //   } else {
  //     Get.offAll(MoodScreen());
  //   }
  // }
  //___________________________________login End_____________________________//

  // Future<void> saveSingleUser(GetSingleUserResponseModel user) async {
  //   return await authServiceInterface.saveSingleUser(user);
  // }
  //
  // Future<GetSingleUserResponseModel> getSaveSingleUser() async {
  //   return await authServiceInterface.getSavedSingleUser();
  // }

  bool isLoggedIn() {
    return authServiceInterface.isLoggedIn();
  }

  bool isGoogleLoggedIn() {
    return authServiceInterface.isGoogleLoggedIn();
  }

  Future<bool> isFirstTimeInstall() async {
    if (await getFirsTimeInstall()) {
      return true;
    } else {
      return false;
    }
  }

  bool logging = false;

  Future<void> logOut() async {
    print('logout button');
    SharedPreferences preferences = await SharedPreferences.getInstance();
    logging = true;
    update();
    Response? response = await authServiceInterface.logout();

    if (isLoggedIn() == true) {
      if (response!.statusCode == 200) {
        // ⚠️ Do NOT remove profile image path
        await preferences.setString(AppConstants.token, '');
        await preferences.setString(AppConstants.refreshToken, '');
        await preferences.setBool('IsLoggedIn', false);
        Get.to(LoginScreen());
        // showCustomSnackBar('You have logout Successfully');
      } else {
        logging = false;
        ApiChecker.checkApi(response);
      }
    }
    update();
  }

  Future<void> permanentDelete() async {
    logging = true;
    update();

    update();
  }

  //___________________________________Register Start_____________________________//
  Future<void> register(
    String fullName,
    String email,
    String password,
    String confirmPassword,
  ) async {
    isLoading = true;
    update();

    Response? response = await authServiceInterface.register(
      fullName,
      email,
      password,
      confirmPassword,
    );

    if (response!.statusCode == 201) {
      registerResponseModel = RegisterResponseModel.fromJson(response.body);

      // 👇 Navigate to OTP screen with email
      Get.to(() => LoginScreen());
    } else {
      isLoading = false;
      ApiChecker.checkApi(response);
    }
    update();
  }
  //___________________________________Register End_____________________________//

  Future<Response> sendOtp({
    required String countryCode,
    required String phone,
  }) async {
    isLoading = true;
    update();

    Response? response = Response();

    update();
    return response;
  }

  Future<void> otpVerification(String otp, String email) async {
    try {
      isLoading = true;
      update();

      Response? response = await authServiceInterface.verifyCode(otp, email);

      if (response != null && response.statusCode == 200) {
        if (response.body['success'] == true) {
          Get.snackbar(
            "Success",
            "OTP verification successful",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.green,
            colorText: Colors.white,
          );

          // ✅ Navigate to ResetPasswordScreen with OTP + email
          Get.to(() => ResetPasswordScreen(otp: otp, email: email));
        } else {
          Get.snackbar(
            "Error",
            response.body['message'] ?? "Invalid OTP",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } else {
        Get.snackbar(
          "Error",
          "Something went wrong. Please try again.",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Unexpected error: $e",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> emailVerification(String otp, String email) async {
    isVerificationLoading = true;
    print('Email $email OTP $otp');
    try {
      Response? response = await authServiceInterface.emailVerification(
        otp,
        email,
      );

      if (response != null && response.statusCode == 200) {
        // showCustomSnackBar('OTP verification successful!');
        // Get.to(() => LoginScreen());
      } else {
        print(response.toString());
        // showCustomSnackBar('OTP verification failed!');
      }
    } catch (e) {
      // showCustomSnackBar('Something went wrong: $e');
    }

    isVerificationLoading = false;
    update();
  }

  Future<void> getSpecificMood() async {
    isLoading = true;
    update();

    Response? response = await authServiceInterface.getSpecificMood();

    if (response!.statusCode == 200) {
      isLoading = false;
      var date = SpecificMoodSubmitDateModel.fromJson(response.body);

      // Check if date data exists and is not null
      if (date.data != null && date.data!.date != null) {
        // Extract the date from the response (assuming 'date' is a String field in the 'Data' class)
        String responseDate = date.data!.date!.substring(0, 10); // Get the 'yyyy-MM-dd' part

        // Compare it with today's date
        if (responseDate == DateTime.now().toString().substring(0, 10)) {
          // If the date matches today's date
          print("Today's mood fetched successfully: $responseDate");
          isTodayMoodSubmitted.value = true;
          print("Today's mood a: " + isTodayMoodSubmitted.value.toString());
          update();
        } else {
          print("Today's mood does not match.");
        }
      } else {
        print("No date found in the response.");
        isTodayMoodSubmitted.value = false;
        update();
      }
    } else {
      print('Failure');
      isTodayMoodSubmitted.value = false;
      isLoading = false;
      ApiChecker.checkApi(response);
    }
    update();
  }



  Future<void> resetPassword(String otp, String email, String password) async {
    isLoading = true;
    update();

    Response? response = await authServiceInterface.resetPassword(
      otp,
      email,
      password,
    );

    if (response!.statusCode == 200) {
      isLoading = false;
      Get.snackbar(
        'Password reset successfully',
        'Your password has been reset',
      );
      Get.offAll(() => LoginScreen());
    } else {
      isLoading = false;
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<void> forgetPassword(String emails) async {
    email = emails;
    isLoading = true;
    update();

    Response? response = await authServiceInterface.forgetPassword(emails);

    if (response?.statusCode == 200) {
      isLoading = false;
      Get.snackbar('successfully sent otp', email);
      Get.to(OtpScreen(email: emails));
    } else {
      isLoading = false;
      // showCustomSnackBar('invalid mail');
    }
    update();
  }

  bool updateFcm = false;

  Future<void> updateAccessAndRefreshToken() async {
    Response? response = await authServiceInterface
        .updateAccessAndRefreshToken();
    if (response?.statusCode == 200) {
      String token = response!.body['accessToken'];
      String refreshToken = response.body['refreshToken'];

      print('accessToken $token NOWW');
      print('refreshToken $refreshToken');

      setUserToken(token, refreshToken, '');
      updateFcm = false;
    } else {
      updateFcm = false;
      ApiChecker.checkApi(response!);
    }

    update();
  }

  String _verificationCode = '';
  String _otp = '';

  String get otp => _otp;

  String get verificationCode => _verificationCode;

  void updateVerificationCode(String query) {
    _verificationCode = query;
    if (_verificationCode.isNotEmpty) {
      _otp = _verificationCode;
    }
    update();
  }

  void clearVerificationCode() {
    updateVerificationCode('');
    _verificationCode = '';
    update();
  }

  bool _isActiveRememberMe = false;

  bool get isActiveRememberMe => _isActiveRememberMe;

  String get confirmPassword => '';

  void toggleTerms() {
    _acceptTerms = !_acceptTerms;
    update();
  }

  void toggleRememberMe() {
    _isActiveRememberMe = !_isActiveRememberMe;
    update();
  }

  void setRememberMe() {
    _isActiveRememberMe = true;
  }

  String getUserToken() {
    return authServiceInterface.getUserToken();
  }

  Future<void> setUserToken(
    String token,
    String refreshToken,
    String userId,
  ) async {
    authServiceInterface.saveUserToken(token, refreshToken, userId);
  }

  Future<bool> getFirsTimeInstall() async {
    return authServiceInterface.isFirstTimeInstall();
  }

  void setFirstTimeInstall() {
    return authServiceInterface.setFirstTimeInstall();
  }

  bool isSingleUserLoading = false;

  //paid user
  RxBool isPaidUser = false.obs;

  Future<void> savePaymentStatusLocally(String status) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_payment_status', status);
    // treat any paid tier as true
    final normalized = status.toLowerCase();
    isPaidUser.value =
        normalized == 'subscriber' ||
        normalized == 'premium' ||
        normalized == 'ultimate';
  }

  Future<void> loadPaymentStatusFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final status = prefs.getString('user_payment_status') ?? 'free';
    final normalized = status.toLowerCase();
    isPaidUser.value =
        normalized == 'subscriber' ||
        normalized == 'premium' ||
        normalized == 'ultimate';
  }
}
