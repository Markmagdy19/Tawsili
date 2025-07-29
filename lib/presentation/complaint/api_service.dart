import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/constants.dart';

const String _baseUrl = '${Constants.baseUrl1}/client/complaints/submit';

class ApiServicee {
  late Dio _dio;

  ApiServicee() {
    // Correctly initialize the class member _dio
    _dio = Dio(
      BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': 'en',
        },
      ),
    )..interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));
  }
  static const String _tokenKey = 'client_token';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<Response> submitComplaint({
    required Map<String, dynamic> complaintData, // This will now include category_id and subscription_type
    List<PlatformFile>? attachments,
  }) async {
    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please log in.');
      }

      FormData formData = FormData.fromMap(complaintData);

      if (attachments != null && attachments.isNotEmpty) {
        for (var file in attachments) {
          if (file.path != null) {
            formData.files.add(
              MapEntry(
                'attachments[]',
                await MultipartFile.fromFile(
                  file.path!,
                  filename: file.name,
                ),
              ),
            );
          } else if (file.bytes != null) {
            formData.files.add(
              MapEntry(
                'attachments[]',
                MultipartFile.fromBytes(
                  file.bytes!,
                  filename: file.name,
                ),
              ),
            );
          } else {
            print('Warning: File ${file.name} has no path or bytes, skipping attachment.');
          }
        }
      }

      final response = await _dio.post(
        _baseUrl,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
        data: formData,
      );

      return response;
    } on DioException catch (e) {
      print('Error submitting complaint: ${e.response?.statusCode} - ${e.message}');
      rethrow;
    } catch (e) {
      print('An unexpected error occurred: $e');
      rethrow;
    }
  }
}