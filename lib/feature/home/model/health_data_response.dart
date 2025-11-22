class HealthDataResponse {
  final bool success;
  final String message;
  final List<HealthData> data;

  HealthDataResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory HealthDataResponse.fromJson(Map<String, dynamic> json) {
    return HealthDataResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => HealthData.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class HealthData {
  final String id;
  final int waterGlasses;
  final int sleepHours;

  HealthData({
    required this.id,
    required this.waterGlasses,
    required this.sleepHours,
  });

  factory HealthData.fromJson(Map<String, dynamic> json) {
    return HealthData(
      id: json['_id'] ?? '',
      waterGlasses: json['waterGlasses'] ?? 0,
      sleepHours: json['sleepHours'] ?? 0,
    );
  }
}
