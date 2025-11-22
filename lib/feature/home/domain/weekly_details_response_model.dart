class WeeklyDetailsResponseModel {
  bool? success;
  String? message;
  List<Data>? data;

  WeeklyDetailsResponseModel({this.success, this.message, this.data});

  factory WeeklyDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    return WeeklyDetailsResponseModel(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null
          ? List<Data>.from(json['data'].map((x) => Data.fromJson(x)))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.map((x) => x.toJson()).toList(),
    };
  }
}

class Data {
  String? day;
  String? date;
  String? mood;

  Data({this.day, this.date, this.mood});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      day: json['day'],
      date: json['date'],
      mood: json['mood'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day': day,
      'date': date,
      'mood': mood,
    };
  }
}
