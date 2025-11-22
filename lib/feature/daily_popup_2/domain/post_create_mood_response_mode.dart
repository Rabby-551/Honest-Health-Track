class CreateMoodResponseModel {
  bool? success;
  String? message;
  Data? data;

  CreateMoodResponseModel({this.success, this.message, this.data});

  CreateMoodResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? userId;
  String? date;
  String? mood;
  String? thoughts;
  int? waterGlasses;
  int? sleepHours;
  String? moodId;
  String? createdAt;
  String? updatedAt;
  int? iV;

  Data({
    this.userId,
    this.date,
    this.mood,
    this.thoughts,
    this.waterGlasses,
    this.sleepHours,
    this.moodId,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  Data.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    date = json['date'];
    mood = json['mood'];
    thoughts = json['thoughts'];
    waterGlasses = json['waterGlasses'];
    sleepHours = json['sleepHours'];
    moodId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['userId'] = this.userId;
    data['date'] = this.date;
    data['mood'] = this.mood;
    data['thoughts'] = this.thoughts;
    data['waterGlasses'] = this.waterGlasses;
    data['sleepHours'] = this.sleepHours;
    data['_id'] = this.moodId;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    return data;
  }
}
