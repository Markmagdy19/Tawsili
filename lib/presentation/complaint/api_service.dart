import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import '../../app/constants.dart';

const String _baseUrl = '${Constants.baseUrl}/v1/complaint'; // Example: '[https://api.yourdomain.com](https://api.yourdomain.com)'

/// A service class to handle all API interactions using the Dio package.
/// This class encapsulates API calls, making them reusable and testable.
class ApiServicee {
  late Dio _dio; // Dio instance for making HTTP requests

  // Constructor for ApiService.
  // It initializes Dio with a base URL and can include interceptors for logging, etc.
  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl, // Set the base URL for all requests made with this Dio instance.
        connectTimeout: const Duration(seconds: 10), // Connection timeout duration.
        receiveTimeout: const Duration(seconds: 10), // Receive timeout duration.
        headers: {
          'Content-Type': 'application/json', // Default content type for requests.
          'Accept': 'application/json', // Expected response content type.
          // You might add an Authorization header here if your API requires a token:
          // 'Authorization': 'Bearer YOUR_AUTH_TOKEN',
        },
      ),
    );

    // Optional: Add interceptors for logging requests and responses, or handling errors.
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true, // Log request payload.
        responseBody: true, // Log response payload.
        requestHeader: true, // Log request headers.
        responseHeader: false, // Don't log response headers.
        error: true, // Log errors.
      ),
    );
  }

  /// Sends a complaint to the API.
  ///
  /// [complaintData]: A map containing the complaint details (e.g., serviceType, subject).
  /// [attachments]: A list of PlatformFile objects to be uploaded as attachments.
  ///
  /// Returns a [Response] object from Dio, which contains the API's response.
  /// Throws a [DioException] if the API call fails.
  Future<Response> submitComplaint({
    required Map<String, dynamic> complaintData,
    List<PlatformFile>? attachments,
  }) async {
    try {
      // Create a FormData object to handle both text fields and files.
      // FormData is necessary when uploading files in multipart/form-data format.
      FormData formData = FormData.fromMap(complaintData);

      // If there are attachments, add them to the FormData.
      if (attachments != null && attachments.isNotEmpty) {
        for (var file in attachments) {
          // Add each file as a MultipartFile.
          // 'attachments[]' is a common field name for multiple file uploads.
          // Adjust 'attachments[]' to whatever your backend API expects for file uploads.
          formData.files.add(
            MapEntry(
              'attachments[]', // The field name for the file in your API.
              // Create a MultipartFile from the file's path and filename.
              // Make sure the file path is valid and accessible.
              await MultipartFile.fromFile(
                file.path!, // Path to the file.
                filename: file.name, // Original name of the file.
              ),
            ),
          );
        }
      }

      // Make a POST request to the '/complaints' endpoint with the FormData.
      // Adjust the endpoint '/complaints' to your actual API endpoint for submitting complaints.
      final response = await _dio.post(
        '/complaints', // Your API endpoint for submitting complaints.
        data: formData, // The data to be sent, including text fields and files.
      );

      return response; // Return the response from the API.
    } on DioException catch (e) {
      // Catch Dio-specific errors (e.g., network issues, HTTP errors).
      print('Error submitting complaint: ${e.response?.statusCode} - ${e.message}');
      rethrow; // Rethrow the error to be handled by the caller.
    } catch (e) {
      // Catch any other unexpected errors.
      print('An unexpected error occurred: $e');
      rethrow; // Rethrow the error.
    }
  }
}
