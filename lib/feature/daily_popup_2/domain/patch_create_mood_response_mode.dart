class SatisfactionResponseModel {
  bool? success;
  String? message;
  Data? data;

  SatisfactionResponseModel({this.success, this.message, this.data});

  SatisfactionResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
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
  String? sId;
  String? createdAt;
  String? updatedAt;
  int? iV;

  Data(
      {this.userId,
        this.date,
        this.mood,
        this.thoughts,
        this.waterGlasses,
        this.sleepHours,
        this.sId,
        this.createdAt,
        this.updatedAt,
        this.iV});

  Data.fromJson(Map<String, dynamic> json) {
    userId = json['userId'];
    date = json['date'];
    mood = json['mood'];
    thoughts = json['thoughts'];
    waterGlasses = json['waterGlasses'];
    sleepHours = json['sleepHours'];
    sId = json['_id'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['userId'] = userId;
    data['date'] = date;
    data['mood'] = mood;
    data['thoughts'] = thoughts;
    data['waterGlasses'] = waterGlasses;
    data['sleepHours'] = sleepHours;
    data['_id'] = sId;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}
