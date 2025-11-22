import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/urls.dart';
import '../../../../helpers/remote/data/api_client.dart';
import '../../controller/notification_controller.dart';

class NotificationScreen extends StatelessWidget {
  NotificationScreen({super.key});

  final NotificationController controller =
  Get.put(NotificationController(apiClient: Get.find<ApiClient>()));

  // Make sure ApiClient is initialized in main.dart before running app
  static Future<void> initDependencies() async {
    final prefs = await SharedPreferences.getInstance();
    final apiClient =
    ApiClient(appBaseUrl: Urls.baseUrl, sharedPreferences: prefs);

    Get.put<ApiClient>(apiClient, permanent: true);
    Get.put<NotificationController>(
        NotificationController(apiClient: apiClient),
        permanent: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.transparent,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.notifications.isEmpty) {
          return const Center(child: Text("No notifications"));
        }

        return ListView.builder(
          itemCount: controller.notifications.length,
          itemBuilder: (context, index) {
            final notification = controller.notifications[index];

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              color: notification.isRead! ? Colors.grey[200] : Colors.white,
              child: ListTile(
                title: Text(notification.title ?? ""),
                subtitle: Text(notification.body ?? ""),
                trailing: notification.isRead!
                    ? null
                    : TextButton(
                  child: const Text("Mark as read"),
                  onPressed: () {
                    controller.markAsRead(notification.id!);
                  },
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
