import 'dart:convert';
import 'dart:developer';
import 'package:get/get_connect/http/src/request/request.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../utils/app_constants.dart';

class ApiClient extends GetxService {
  String appBaseUrl = 'https://api.unfilteredapp.info/api/v1';
  final String appBaseUrls = 'https://api.unfilteredapp.info/api/v1';

  final SharedPreferences sharedPreferences;

  static final String noInternetMessage = 'connection to api server failed'.tr;

  final int timeoutInSeconds = 30;

  late String token;
  late Map<String, String> _mainHeaders;

  ApiClient({required this.appBaseUrl, required this.sharedPreferences}) {
    token = sharedPreferences.getString(AppConstants.token) ?? '';
    if (kDebugMode) {
      print('Token: $token');
    }
    updateHeader(token);
  }



  Map<String, dynamic> updateHeader(String token) {
    Map<String, String> header = {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };

    _mainHeaders = header;
    print("urls: $_mainHeaders");
    return _mainHeaders;
  }

  Future<Response> getData(
    String uri, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
  }) async {
    print("urls: $uri");
    try {
      if (kDebugMode) {
        debugPrint('====> API Call: $uri\nHeader: $_mainHeaders');
      }
      SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
      String? token = sharedPreferences.getString(AppConstants.token);
      if (token != null && token.isNotEmpty) {
        updateHeader(token);  // Update header with the latest token
      }

      http.Response response = await http
          .get(Uri.parse(appBaseUrls + uri), headers: headers ?? _mainHeaders)
          .timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(response, uri);
    } catch (e) {
      return Response(statusCode: 1, statusText: "No Internet connection");
    }
  }

  Future<Response> postData(
    String uri,
    dynamic body, {
    Map<String, String>? headers,
  }) async {
    try {
      if (true) {
        debugPrint('====> API Call: $appBaseUrls$uri\nHeader: $_mainHeaders');
        debugPrint('====> API Body: $body');
      }
      SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
      String? token = sharedPreferences.getString(AppConstants.token);
      if (token != null && token.isNotEmpty) {
        updateHeader(token);  // Update header with the latest token
      }
      http.Response response = await http
          .post(
            Uri.parse(appBaseUrls + uri),
            body: jsonEncode(body),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(response, uri);
    } catch (e) {
      print("$e---------------------------------------");

      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

Future<Response> patchMultipartData(
  String api,
  Map<String, String> body,
  MultipartBody? profileImage, {
  Map<String, String>? headers,
}) async {
  try {

    var request = http.MultipartRequest('PATCH', Uri.parse(appBaseUrls + api));
    if (kDebugMode) {
      debugPrint(
        'API Call:::: req >> ${request.url.path} \n method >> ${request.method} \n headers >> ${headers ?? _mainHeaders} \n body >> $body',
      );
    }

    // Add headers
    request.headers.addAll(headers ?? _mainHeaders);

    // Remove 'avatar' key from body if present
    Map<String, String> filteredBody = Map.from(body);
    filteredBody.remove('avatar');
    request.fields.addAll(filteredBody);

    // Handle profile image upload
    if (profileImage != null && profileImage.file != null) {
      final file = profileImage.file!;

      // Use proper streaming to avoid memory issues
      final fileStream = file.openRead();
      final fileLength = await file.length();

      request.files.add(
        http.MultipartFile(
          'avatar', // Backend field name
          fileStream,
          fileLength,
          filename: file.path.split('/').last,
        ),
      );
    }
    debugPrint('Sending multipart PATCH request to ${request.url}');
    // Send request with timeout
    var streamedResponse = await request.send().timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        throw Exception('Request timeout');
      },
    );

    var response = await http.Response.fromStream(streamedResponse);

    // Log response (consider privacy - don't log sensitive data)
    if (true) {
      debugPrint('Response ml: ${response.statusCode} - ${response.body}');
    }

    if (response.statusCode == 500) {
      throw Exception("Server error: ${response.statusCode}");
    }

    return handleResponse(response, appBaseUrl + api);

  } catch (e) {
    debugPrint('Multipart PATCH Error: $e');

    // Return appropriate error response based on error type
    if (e.toString().contains('timeout')) {
      return Response(
        statusCode: 408,
        statusText: "Request timeout",
      );
    } else if (e.toString().contains('SocketException')) {
      return Response(
        statusCode: 503,
        statusText: "Network unavailable",
      );
    } else {
      return Response(
        statusCode: 500,
        statusText: "Failed to update profile: ${e.toString()}",
      );
    }
  }
}
  Future<Response> postMultipartDataBug(
    String uri,
    Map<String, String> body,
    MultipartBody? image, {
    Map<String, String>? headers,
  }) async {
    try {
      String apiUrl =
          "https://backend-esterjaku123-2.onrender.com/api/v1/user/update-userProfile";

      if (kDebugMode) {
        log(
          'API Call: $apiUrl\nHeaders: ${headers ?? _mainHeaders}\nBody: $body',
        );
      }

      var request = http.MultipartRequest('PUT', Uri.parse(apiUrl));

      // Add headers
      request.headers.addAll(headers ?? _mainHeaders);

      // Remove 'avatar' key from body before sending
      Map<String, String> filteredBody = Map.from(body);
      filteredBody.remove('image');
      request.fields.addAll(filteredBody);

      // Handle profile image upload
      if (image != null && image.file != null) {
        var file = image.file!;
        request.files.add(
          http.MultipartFile(
            'image', // This must match the backend field name
            file.readAsBytes().asStream(),
            await file.length(),
            filename: file.path.split('/').last, // Extract filename from path
          ),
        );
      }

      // Send request
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      // Log full response
      log('Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 500) {
        throw Exception("Server error: ${response.body}");
      }

      return handleResponse(response, apiUrl);
    } catch (e) {
      print('Error: $e');
      return Response(
        statusCode: 3000,
        statusText: "Failed to update profile. Server error.",
      );
    }
  }

  Future<Response> patchData(
    String uri,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    try {
      debugPrint('====> API PATCH Call: $uri\nHeader: $_mainHeaders');
      debugPrint('====> API PATCH Body: $body');

      http.Response response = await http
          .patch(
            Uri.parse(appBaseUrls + uri),
            body: jsonEncode(body),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: timeoutInSeconds));

      return handleResponse(response, uri);
    } catch (e) {
      print('PATCH Error: $e');
      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  // Future<Response> postMultipartData(String uri, Map<String, String> body,  MultipartBody? profileImage, {Map<String, String>? headers}) async {
  //   try {
  //     if(kDebugMode) {
  //
  //       log('====> API Call: $appBaseUrln$uri\nHeader: $_mainHeaders');
  //     }
  //
  //     http.MultipartRequest request = http.MultipartRequest('POST', Uri.parse("https://backend-david-weijian.onrender.com/api/v1/user/update-userProfile")
  //     );
  //
  //     request.headers.addAll(headers ?? _mainHeaders);
  //
  //     if(profileImage != null){
  //       if(profileImage.file != null) {
  //         Uint8List list = await profileImage.file!.readAsBytes();
  //         request.files.add(http.MultipartFile(
  //           profileImage.key, profileImage.file!.readAsBytes().asStream(), list.length,
  //           filename: '${DateTime.now().toString()}.png',
  //         ));
  //       }
  //     }
  //
  //     request.fields.addAll(body);
  //
  //     http.Response response = await http.Response.fromStream(await request.send());
  //
  //     return handleResponse(response, appBaseUrln+uri);
  //   } catch (e) {
  //     print(e.toString());
  //     return Response(statusCode: 3000, statusText: noInternetMessage);
  //   }
  // }

  // Future<Response> postMultipartDataConversation(
  //     String? uri,
  //     Map<String, String> body,
  //     List<MultipartBody>? multipartBody,
  //     {Map<String, String>? headers,PlatformFile? otherFile}) async {
  //
  //   http.MultipartRequest request = http.MultipartRequest('POST', Uri.parse(appBaseUrl+uri!));
  //   request.headers.addAll(headers ?? _mainHeaders);
  //
  //   if(otherFile != null) {
  //     request.files.add(http.MultipartFile('files[${multipartBody!.length}]', otherFile.readStream!, otherFile.size, filename: basename(otherFile.name)));
  //   }
  //   if(multipartBody!=null){
  //     for(MultipartBody multipart in multipartBody) {
  //       Uint8List list = await multipart.file!.readAsBytes();
  //       request.files.add(http.MultipartFile(
  //         multipart.key, multipart.file!.readAsBytes().asStream(), list.length, filename:'${DateTime.now().toString()}.png',
  //       ));
  //     }
  //   }
  //   request.fields.addAll(body);
  //   http.Response response = await http.Response.fromStream(await request.send());
  //   return handleResponse(response, uri);
  // }

  Future<Response> putData(
    String uri,
    dynamic body, {
    Map<String, String>? headers,
  }) async {
    try {
      if (kDebugMode) {
        log('====> API Call: $uri\nHeader: $_mainHeaders');
        log('====> API Body: $body');
      }
      http.Response response = await http
          .put(
            Uri.parse(appBaseUrls + uri),
            body: jsonEncode(body),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(response, uri);
    } catch (e) {
      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Future<Response> deleteData(
    String uri, {
    Map<String, String>? headers,
  }) async {
    try {
      if (kDebugMode) {
        log('====> API Call: $uri\nHeader: $_mainHeaders');
      }
      http.Response response = await http
          .delete(
            Uri.parse(appBaseUrls + uri),
            headers: headers ?? _mainHeaders,
          )
          .timeout(Duration(seconds: timeoutInSeconds));
      return handleResponse(response, uri);
    } catch (e) {
      print(e.toString());
      return Response(statusCode: 1, statusText: noInternetMessage);
    }
  }

  Response handleResponse(http.Response response, String uri) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
      debugPrint("response from api call >>>>> ${body.toString()}");
      // ignore: empty_catches
    } catch (e) {}
    Response localResponse = Response(
      body: body ?? response.body,
      bodyString: response.body.toString(),
      request: Request(
        headers: response.request!.headers,
        method: response.request!.method,
        url: response.request!.url,
      ),
      headers: response.headers,
      statusCode: response.statusCode,
      statusText: response.reasonPhrase,
    );

    // if(localResponse.statusCode != 200 && localResponse.body != null && localResponse.body is !String) {
    //   if(localResponse.body.toString().startsWith('{errors: [{code:')) {
    //     ErrorResponse errorResponse = ErrorResponse.fromJson(localResponse.body);
    //     localResponse = Response(statusCode: localResponse.statusCode, body: localResponse.body, statusText: errorResponse.errors![0].message);
    //   }else if(localResponse.body.toString().startsWith('{message')) {
    //     localResponse = Response(statusCode: localResponse.statusCode, body: localResponse.body, statusText: localResponse.body['message']);
    //   }
    // }
    // else if(localResponse.statusCode != 200 ) {
    //
    //   localResponse = Response(statusCode: localResponse.statusCode, body: localResponse.body, statusText: localResponse.body['message']);
    //
    // }

    if (kDebugMode) {
      log(
        '====> API Response: [${localResponse.statusCode}] $uri\n${localResponse.body}',
      );
    }
    return localResponse;
  }
}

class MultipartBody {
  String key;
  XFile? file;
  MultipartBody(this.key, this.file);
}

// class MultipartDocument {
//   String key;
//   PlatformFile? file;
//   MultipartDocument(this.key, this.file);
// }
