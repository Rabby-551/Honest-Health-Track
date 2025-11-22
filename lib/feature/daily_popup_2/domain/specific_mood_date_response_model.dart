class SpecificMoodSubmitDateModel {
  bool? success;
  String? message;
  Data? data;

  // Constructor for initialization
  SpecificMoodSubmitDateModel({this.success, this.message, this.data});

  // Factory method to create an instance from JSON
  SpecificMoodSubmitDateModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  // Method to convert the object to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = <String, dynamic>{};
    dataMap['success'] = this.success;
    dataMap['message'] = this.message;
    if (this.data != null) {
      dataMap['data'] = this.data!.toJson();
    }
    return dataMap;
  }
}

class Data {
  String? date;

  // Constructor for initialization
  Data({this.date});

  // Factory method to create an instance from JSON
  Data.fromJson(Map<String, dynamic> json) {
    date = json['date'];
  }

  // Method to convert the object to JSON
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = <String, dynamic>{};
    dataMap['date'] = this.date;
    return dataMap;
  }
}

void main() {
  // Example of creating an instance using the constructor
  SpecificMoodSubmitDateModel moodModel = SpecificMoodSubmitDateModel(
    success: true,
    message: "Mood submitted successfully",
    data: Data(date: "2025-11-17"),
  );

  // Convert the object to JSON and print it
  Map<String, dynamic> json = moodModel.toJson();
  print(json);

  // Create an instance from JSON and print the date
  SpecificMoodSubmitDateModel newMoodModel = SpecificMoodSubmitDateModel.fromJson({
    "success": true,
    "message": "Mood submitted successfully",
    "data": {"date": "2025-11-17"},
  });
  print(newMoodModel.data?.date);  // Output: 2025-11-17
}
