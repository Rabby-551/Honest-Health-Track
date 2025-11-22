class Urls {
  static const String baseUrl = "";
  //'https://backend-esterjaku123-2.onrender.com/api/v1';

  ///////////////////// Authentication URLs Start /////////////////////

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logOut = '/auth/logout';
  static const String refreshAccessToken = '/api/v1/auth/refresh-access-token';
  static const String forgetPassword = '/auth/forget';
  static const String resetPassword = '/auth/reset-password';
  static const String changePassword = '/user/change-password';

  static const String emailVerification = '/auth/verify-email';

  static const String postUpdateUser = '/user/update-user';

  static const String getSingleUser = '/user/get-user/';
  static const String getSpecificMood = '/mood/specific-moods';

  static const String deletePortfolio = '/protfolio/';

  static const String patchUpdatePortfolio = '/protfolio/';

  static const String getWithPaymentSingleUser = '/user/get-user/';

  static const String postCreateMood = '/mood/';
  static String patchSatisfaction(String id) => '/mood/$id';

  ///////////////////// Authentication URLs End /////////////////////

  //////////////////// News URLs Start //////////////////////////////

  static const String getAllNewsList = '/admin/news/all-news/';
  static const String getASingleNews = '/admin/news/';
  static const String getMarketNews = '/admin/news/market-news';
  static const String getPortfolioNews = '/admin/news/get-protfolio-news';
  static const String getDeepResearchNews = '/admin/news/deep-research';

  static const String getWeeklyDetails = '/mood/weekly';
  static const String monthlyInsights = '/mood/insights/monthly';
  static const String daysInsights = '/mood/insights/7days';
  static const String getWeeklySAverage = '/mood/average-weekly';
  static const String getNotification = '/notifications/';
  static  String getSpacificMood(String modeId) => '/mood/specific-moods/$modeId';
  static const String getMarkAsReadNotification =
      '/notifications/:notificationId/read';

  //////////////////// News URLs End //////////////////////////////

  static const String verifyCode = '/auth/verify-otp';
  //static const String logOut = '/api/v1/auth/logout';

  static const String getProfile = '$baseUrl/user/profile';
  static const String updateProfile = '/user/update-profile';
  static const String newChangePassword = '$baseUrl/user/change-password';
  static const String mood = '/mood/';
  static String satisfaction(String moodId) => '$baseUrl/mood/$moodId';
  static const String moodList = '$baseUrl/mood/all';
  static String moodDetails(String moodId) => '$baseUrl/mood/details/$moodId';
  static String updateWaterOrSleep(String moodId) =>
      '$baseUrl/mood/$moodId/tracker';

  static const String getGlassSleep = '$baseUrl/mood/glass-sleep';
}
