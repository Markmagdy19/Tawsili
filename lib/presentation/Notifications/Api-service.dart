import 'package:dio/dio.dart';

import '../../app/constants.dart'; // Make sure this path is correct for your Constants class
import '../../domain/models/Notification/model.dart'; // Import your data models

class NotificationApiService {
  final Dio _dio = Dio();

  Future<NotificationResponse> getNotifications() async {
    // Ensure Constants.baseUrl is correctly defined in your constants.dart file
    // Example: static const String baseUrl = "https://your-api-base-url.com";
    final String apiUrl = '${Constants.baseUrl}/v1/client/notifications';
    print('Attempting to fetch notifications from API: $apiUrl');

    try {
      final response = await _dio.get(apiUrl);

      print('API Response Status Code: ${response.statusCode}');
      print('API Response Data: ${response.data}');

      if (response.statusCode == 200) {
        // Assuming the API returns a map directly
        return NotificationResponse.fromJson(response.data);
      } else {
        throw Exception('Failed to load notifications: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response != null) {
        print('Dio error! Response available.');
        print('STATUS: ${e.response?.statusCode}');
        print('DATA: ${e.response?.data}');
        print('HEADERS: ${e.response?.headers}');
      } else {
        print('Dio error! No response received.');
        print('Error sending request: ${e.message}');
      }
      throw Exception('Failed to load notifications: ${e.message}');
    } catch (e) {
      print('Generic error fetching notifications: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }
}