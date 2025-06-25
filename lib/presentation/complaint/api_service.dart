import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import '../../app/constants.dart';

const String _baseUrl = '${Constants.baseUrl}/v1/complaint';

class ApiServicee {
  late Dio _dio;

  // Corrected constructor name to match the class name
  ApiServicee() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        requestHeader: true,
        responseHeader: false,
        error: true,
      ),
    );
  }

  Future<Response> submitComplaint({
    required Map<String, dynamic> complaintData,
    List<PlatformFile>? attachments,
  }) async {
    try {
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