// lib/feature/mood_details_list/modes/mode_list_model.dart
class ModeListModel {
  final bool success;
  final String message;
  final List<MoodItem> data;

  ModeListModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ModeListModel.fromJson(Map<String, dynamic> json) {
    return ModeListModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => MoodItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MoodItem {
  final String id;
  final String userId;
  final DateTime? date;
  final String mood;
  final String thoughts;
  final int waterGlasses;
  final int sleepHours;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MoodItem({
    required this.id,
    required this.userId,
    required this.mood,
    required this.thoughts,
    required this.waterGlasses,
    required this.sleepHours,
    this.date,
    this.createdAt,
    this.updatedAt,
  });

  factory MoodItem.fromJson(Map<String, dynamic> json) {
    return MoodItem(
      id: (json['_id'] ?? json['sId'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      date: _tryParseDate(json['date']),
      mood: (json['mood'] ?? '').toString(),
      thoughts: (json['thoughts'] ?? '').toString(),
      waterGlasses: (json['waterGlasses'] ?? 0) is int
          ? json['waterGlasses']
          : int.tryParse(json['waterGlasses']?.toString() ?? '0') ?? 0,
      sleepHours: (json['sleepHours'] ?? 0) is int
          ? json['sleepHours']
          : int.tryParse(json['sleepHours']?.toString() ?? '0') ?? 0,
      createdAt: _tryParseDate(json['createdAt']),
      updatedAt: _tryParseDate(json['updatedAt']),
    );
  }

  static DateTime? _tryParseDate(dynamic v) {
    if (v == null) return null;
    try {
      return DateTime.parse(v.toString()).toLocal();
    } catch (_) {
      return null;
    }
  }
}
