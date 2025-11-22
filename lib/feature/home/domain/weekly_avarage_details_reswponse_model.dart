class WeeklyAverageDetailsResponseModel {
  bool? success;
  String? message;
  Data? data;

  WeeklyAverageDetailsResponseModel({this.success, this.message, this.data});

  WeeklyAverageDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
}

class Data {
  int? totalDays;
  Map<String, int>? moodCounts;
  TopMood? topMood;

  Data({this.totalDays, this.moodCounts, this.topMood});

  Data.fromJson(Map<String, dynamic> json) {
    totalDays = json['totalDays'];
    if (json['moodCounts'] != null) {
      // Convert dynamic map to Map<String,int>
      moodCounts = Map<String, int>.from(json['moodCounts']);
    }
    topMood =
    json['topMood'] != null ? TopMood.fromJson(json['topMood']) : null;
  }
}

class TopMood {
  String? mood;
  int? count;

  TopMood({this.mood, this.count});

  TopMood.fromJson(Map<String, dynamic> json) {
    mood = json['mood'];
    count = json['count'];
  }
}
