class GetSpecificMoodResponseModel {
  bool? success;
  String? message;
  List<Data>? data;

  GetSpecificMoodResponseModel({this.success, this.message, this.data});

  // Constructor for creating an object from JSON
  GetSpecificMoodResponseModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }

  // Method for converting the object back into a JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = <String, dynamic>{};
    dataMap['success'] = this.success;
    dataMap['message'] = this.message;
    if (this.data != null) {
      dataMap['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return dataMap;
  }
}

class Data {
  String? sId;
  String? date;

  Data({this.sId, this.date});

  // Constructor for creating an object from JSON
  Data.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    date = json['date'];
  }

  // Method for converting the object back into a JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = <String, dynamic>{};
    dataMap['_id'] = this.sId;
    dataMap['date'] = this.date;
    return dataMap;
  }
}
