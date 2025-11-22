class Get7DaysDetailsResponseModel {
  bool success;
  String message;
  List<Data> data;

  Get7DaysDetailsResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory Get7DaysDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    return Get7DaysDetailsResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? List<Data>.from(
        (json['data'] as List).map((x) => Data.fromJson(x)),
      )
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((x) => x.toJson()).toList(),
    };
  }
}

class Data {
  String date;
  String mood;

  Data({
    required this.date,
    required this.mood,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      date: json['date'] ?? '',
      mood: json['mood'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'mood': mood,
    };
  }
}
