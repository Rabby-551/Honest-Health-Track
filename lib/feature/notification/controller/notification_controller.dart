import 'dart:convert';
import 'package:get/get.dart';
import '../../../core/constants/urls.dart';
import '../../../helpers/remote/data/api_client.dart';
import '../domain/notification_response_model.dart';

class NotificationController extends GetxController {
  final ApiClient apiClient;

  NotificationController({required this.apiClient});

  var isLoading = false.obs;
  var errorMessage = ''.obs;
  var notifications = <NotificationData>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  /// Fetch all notifications
  Future<void> fetchNotifications() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await apiClient.getData(Urls.getNotification);

      if (response != null && response.statusCode == 200) {
        final Map<String, dynamic> jsonData = response.body is String
            ? json.decode(response.body)
            : response.body;

        final result = GetNotificationResponseModel.fromJson(jsonData);

        notifications.value = result.data ?? [];
      } else {
        errorMessage.value = 'Failed to fetch notifications';
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Mark a notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      final response = await apiClient.putData(
        "${Urls.getMarkAsReadNotification}/$notificationId",
        json.encode({'id': notificationId}),
      );

      if (response != null && response.statusCode == 200) {
        int index = notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          notifications[index].isRead = true;
          notifications.refresh();
        }
        Get.snackbar("Success", "Marked as read");
      } else {
        Get.snackbar("Error", "Failed to mark as read");
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }
}
