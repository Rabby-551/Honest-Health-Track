
import 'package:flutter_esterjaku123/feature/insight/controller/7_days_chart_controller.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../feature/auth/controller/auth_controller.dart';
import '../feature/auth/repositories/auth_repository.dart';
import '../feature/auth/repositories/auth_repository_interface.dart';
import '../feature/auth/services/auth_service.dart';
import '../feature/auth/services/auth_service_interface.dart';
// import '../feature/daily_popup_2/controller/mood_controller.dart';
// import '../feature/daily_popup_2/repositories/mood_repository.dart';
// import '../feature/daily_popup_2/repositories/mood_repository_interface.dart';
// import '../feature/daily_popup_2/services/mood_service.dart';
// import '../feature/daily_popup_2/services/mood_service_interface.dart';
import 'remote/data/api_client.dart';
import '../feature/profile/controller/profile_controller.dart';

Future<void> initDI() async{

  SharedPreferences prefs = await SharedPreferences.getInstance();

  // ApiClient apiClient = ApiClient(appBaseUrl: 'https://api.unfilteredapp.info/api/v1', sharedPreferences: prefs);
  // ApiClient apiClient = ApiClient(appBaseUrl: 'http://localhost:5000/api/v1', sharedPreferences: prefs);


  //////////// Auth Service, Repository and Controller Start ////////////////////////////////

  Get.lazyPut(() => ApiClient(appBaseUrl: 'appBaseUrl', sharedPreferences: prefs));

  Get.lazyPut(()=> AuthRepository(apiClient: Get.find(), sharedPreferences: prefs));
  AuthRepositoryInterface authRepositoryInterface = AuthRepository(apiClient: Get.find(), sharedPreferences: prefs);
  Get.lazyPut(()=> authRepositoryInterface);
  AuthServiceInterface authServiceInterface = AuthService(Get.find());

  Get.lazyPut(() => authServiceInterface);

  Get.lazyPut(()=> SevenDaysChartController(apiClient: Get.find()));
  // Get.lazyPut(()=> StripeService());
  Get.lazyPut(()=> AuthController(authServiceInterface: Get.find(), sevenDaysChartController: Get.find(), ));
      // service: Get.find()));
  // Get.lazyPut(()=> AuthService(Get.find()));


  //////////// Auth Service, Repository and Controller end ////////////////////////////////

  //////////// Profile Service, Repository and Controller Start ////////////////////////////////

  Get.lazyPut(() => ProfileController());

  //////////// Profile Service, Repository and Controller end ////////////////////////////////


// // Add to your dependency injection setup
//   void setupDependencies() {
//     // Initialize your dependencies
//     Get.lazyPut(() => ApiClient(appBaseUrl: '', sharedPreferences: prefs));
//     //Get.lazyPut(() => SharedPreferences.getInstance());
 
//     Get.lazyPut(() => MoodRepository(
//       apiClient: Get.find<ApiClient>(),
//       sharedPreferences: Get.find<SharedPreferences>(),
//     ));

//     Get.lazyPut<MoodRepositoryInterface>(() => Get.find<MoodRepository>());

//     Get.lazyPut(() => MoodService(
//       moodRepositoryInterface: Get.find<MoodRepositoryInterface>(),
//     ));

//     Get.lazyPut<MoodServiceInterface>(() => Get.find<MoodService>());

//     Get.lazyPut(() => CreateMoodController(
//       moodRepository: Get.find<MoodRepositoryInterface>(),
//     ));
//   }

}
