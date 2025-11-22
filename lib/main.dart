import 'package:flutter/material.dart';
import 'package:flutter_esterjaku123/core/constants/urls.dart';
import 'package:flutter_esterjaku123/core/theme/app_theme.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'feature/home/controller/weekly_avarage_controller.dart';
import 'feature/profile/controller/profile_controller.dart';
import 'feature/splash_screen/splash_screen.dart';
import 'helpers/dependency_injection.dart';
import 'helpers/remote/data/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDI();
  final prefs = await SharedPreferences.getInstance();
  Get.put<SharedPreferences>(prefs);

  Get.lazyPut(() => ProfileController());


  // ✅ Initialize ApiClient with prefs
  final apiClient = ApiClient(
    appBaseUrl: Urls.baseUrl,
    sharedPreferences: prefs,
  );

  // ✅ Register WeeklyAverageController
  Get.put(WeeklyAverageController(apiClient: apiClient));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      themeMode: ThemeMode.dark,
      title: 'Flutter Demo',

      home: SplashScreen(),


      // home: LoginScreen(),
      // home: BottomNavBarScreen(),
    );
  }
}
// {
//   "waterGlasses": 8,
//   "sleepHours": 7
// }


// user@example.com

// somthinge chainge