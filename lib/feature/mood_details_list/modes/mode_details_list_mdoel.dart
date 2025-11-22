// lib/feature/mood_details_list/modes/mode_details_list_mdoel.dart

class ModeDetailsListModel {
  final bool success;
  final String message;
  final MoodDetails data;

  ModeDetailsListModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ModeDetailsListModel.fromJson(Map<String, dynamic> json) {
    return ModeDetailsListModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: MoodDetails.fromJson(json['data'] ?? {}),
    );
  }
}

class MoodDetails {
  final String id;
  final String userId;
  final DateTime? date;
  final String mood;
  final String thoughts;
  final int waterGlasses;
  final int sleepHours;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String satisfaction;
  final String title;
  final String motivation;
  final DetailsType? detailsType;
  final WaterInfo? water;
  final SleepInfo? sleep;

  MoodDetails({
    required this.id,
    required this.userId,
    required this.mood,
    required this.thoughts,
    required this.waterGlasses,
    required this.sleepHours,
    required this.satisfaction,
    required this.title,
    required this.motivation,
    this.date,
    this.createdAt,
    this.updatedAt,
    this.detailsType,
    this.water,
    this.sleep,
  });

  factory MoodDetails.fromJson(Map<String, dynamic> json) {
    return MoodDetails(
      id: (json['_id'] ?? '').toString(),
      userId: (json['userId'] ?? '').toString(),
      date: _tryParseDate(json['date']),
      mood: (json['mood'] ?? '').toString(),
      thoughts: (json['thoughts'] ?? '').toString(),
      waterGlasses: _toInt(json['waterGlasses']),
      sleepHours: _toInt(json['sleepHours']),
      createdAt: _tryParseDate(json['createdAt']),
      updatedAt: _tryParseDate(json['updatedAt']),
      satisfaction: (json['satisfaction'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      motivation: (json['motivation'] ?? '').toString(),
      detailsType: json['detailsType'] != null
          ? DetailsType.fromJson(json['detailsType'] as Map<String, dynamic>)
          : null,
      water: json['water'] != null
          ? WaterInfo.fromJson(json['water'] as Map<String, dynamic>)
          : null,
      sleep: json['sleep'] != null
          ? SleepInfo.fromJson(json['sleep'] as Map<String, dynamic>)
          : null,
    );
  }
}

class DetailsType {
  final String type;
  final String svg;

  DetailsType({required this.type, required this.svg});

  factory DetailsType.fromJson(Map<String, dynamic> json) {
    return DetailsType(
      type: (json['type'] ?? '').toString(),
      svg: (json['svg'] ?? '').toString(),
    );
  }
}

class WaterInfo {
  final int glasses;
  final String note;

  WaterInfo({required this.glasses, required this.note});

  factory WaterInfo.fromJson(Map<String, dynamic> json) {
    return WaterInfo(
      glasses: _toInt(json['glasses']),
      note: (json['note'] ?? '').toString(),
    );
  }
}

class SleepInfo {
  final int hours;
  final String note;

  SleepInfo({required this.hours, required this.note});

  factory SleepInfo.fromJson(Map<String, dynamic> json) {
    return SleepInfo(
      hours: _toInt(json['hours']),
      note: (json['note'] ?? '').toString(),
    );
  }
}

int _toInt(dynamic v) {
  if (v is int) return v;
  return int.tryParse(v?.toString() ?? '0') ?? 0;
}

DateTime? _tryParseDate(dynamic v) {
  if (v == null) return null;
  try {
    return DateTime.parse(v.toString()).toLocal();
  } catch (_) {
    return null;
  }
}
