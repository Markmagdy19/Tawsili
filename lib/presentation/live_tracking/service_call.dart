import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart'; // Import Dio

typedef ResSuccess = Future<void> Function(Map<String, dynamic>);
typedef ResFailure = Future<void> Function(dynamic);

class ServiceCall {
  static String userUUID = "";
  static final Dio _dio = Dio(); // Create a Dio instance

  static void post(Map<String, dynamic> parameter, String path,
      ResSuccess? withSuccess, ResFailure? failure) {
    Future(() async {
      try {

        final options = Options(
          contentType: Headers.formUrlEncodedContentType,
        );

        final response = await _dio.post(
          path,
          data: parameter,
          options: options,
        );

        if (kDebugMode) {
          print(response.data);
        }


        if (response.data is Map<String, dynamic>) {
          if (withSuccess != null) withSuccess(response.data as Map<String, dynamic>);
        } else if (response.data is String) {

          try {
            var jsonObj = json.decode(response.data) as Map<String, dynamic>? ?? {};
            if (withSuccess != null) withSuccess(jsonObj);
          } catch (e) {
            if (failure != null) failure("Failed to decode JSON: $e");
          }
        } else {
          if (failure != null) failure("Unexpected response data type: ${response.data.runtimeType}");
        }
      } on DioError catch (e) { // Catch DioError for network and API errors
        if (kDebugMode) {
          print("Dio Error: ${e.message}");
          if (e.response != null) {
            print("Response data: ${e.response?.data}");
            print("Response headers: ${e.response?.headers}");
            print("Response status code: ${e.response?.statusCode}");
          } else {
            print("Request options: ${e.requestOptions}");
          }
        }
        if (failure != null) failure(e);
      } catch (e) { // Catch any other general errors
        if (kDebugMode) {
          print("General Error: $e");
        }
        if (failure != null) failure(e);
      }
    });
  }
}