class MonthlyDetailsResponseModel {
  bool? success;
  String? message;
  Data? data;

  MonthlyDetailsResponseModel({this.success, this.message, this.data});

  MonthlyDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = {};
    dataMap['success'] = success;
    dataMap['message'] = message;
    if (data != null) dataMap['data'] = data!.toJson();
    return dataMap;
  }
}

class Data {
  MoodCounts? moodCounts;
  List<Satisfaction>? satisfaction;

  Data({this.moodCounts, this.satisfaction});

  Data.fromJson(Map<String, dynamic> json) {
    moodCounts =
    json['moodCounts'] != null ? MoodCounts.fromJson(json['moodCounts']) : null;

    if (json['satisfaction'] != null) {
      satisfaction = <Satisfaction>[];
      json['satisfaction'].forEach((v) {
        satisfaction!.add(Satisfaction.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = {};
    if (moodCounts != null) dataMap['moodCounts'] = moodCounts!.toJson();
    if (satisfaction != null) {
      dataMap['satisfaction'] = satisfaction!.map((v) => v.toJson()).toList();
    }
    return dataMap;
  }
}

class MoodCounts {
  Map<String, int> moods = {};

  MoodCounts();

  MoodCounts.fromJson(Map<String, dynamic> json) {
    json.forEach((key, value) {
      moods[key] = value ?? 0;
    });
  }

  Map<String, dynamic> toJson() => moods;

  bool get isEmpty => moods.isEmpty;

  int get total => moods.values.fold(0, (sum, val) => sum + val);
}

class Satisfaction {
  String? name;
  int? days;

  Satisfaction({this.name, this.days});

  Satisfaction.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    days = json['days'];
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'days': days,
    };
  }
}
