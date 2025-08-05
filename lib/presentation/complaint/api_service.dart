import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/constants.dart';

// Base URL for complaint submission
const String _submitComplaintBaseUrl = '${Constants.baseUrl1}/client/complaints/submit';

// Base URL for fetching support history (complaints or chat)
const String _fetchSupportHistoryBaseUrl = '${Constants.baseUrl1}/client/support/history';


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

  /// Submits a new complaint with the given data and optional attachments.
  ///
  /// [complaintData]: A map containing the complaint details (e.g., category_id, subscription_type).
  /// [attachments]: A list of PlatformFile objects to be attached to the complaint.
  Future<Response> submitComplaint({
    required Map<String, dynamic> complaintData,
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
        _submitComplaintBaseUrl, // Use the specific submit URL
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

  /// Fetches a list of support items (complaints or chats) by their type.
  ///
  /// [type]: The type of the items to fetch, either 'complaint' or 'chat'.
  /// Returns a list of Complaint objects.
  Future<List<Complaint>> fetchSupportHistoryByType(String type) async {
    if (type != 'complaint' && type != 'chat') {
      throw ArgumentError('Invalid type provided. Must be "complaint" or "chat".');
    }

    try {
      final token = await _getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please log in.');
      }

      // Construct the URL dynamically based on the type
      final String url = '$_fetchSupportHistoryBaseUrl?type=$type';

      final response = await _dio.get(
        url,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      // Assuming the API returns a list of JSON objects
      if (response.data is List) {
        return (response.data as List)
            .map((json) => Complaint.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Unexpected response format: Expected a list.');
      }
    } on DioException catch (e) {
      print('Error fetching $type history: ${e.response?.statusCode} - ${e.message}');
      rethrow;
    } catch (e) {
      print('An unexpected error occurred: $e');
      rethrow;
    }
  }
}

/// A simple model to represent the complaint data received from the API.
class Complaint {
  final int id;
  final String data;
  final String lastUpdated;

  Complaint({
    required this.id,
    required this.data,
    required this.lastUpdated,
  });

  // Factory constructor to create a Complaint object from a JSON map.
  factory Complaint.fromJson(Map<String, dynamic> json) {
    return Complaint(
      id: json['id'] as int,
      data: json['data'] as String,
      lastUpdated: json['last_updated'] as String,
    );
  }

  // Method to convert a Complaint object to a JSON map (optional, but good practice).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'data': data,
      'last_updated': lastUpdated,
    };
  }
}
