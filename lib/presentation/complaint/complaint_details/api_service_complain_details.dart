import 'package:dio/dio.dart';
import '../../../app/constants.dart';
import 'complaint_details_model.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio = Dio(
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
  static const String _tokenKey = 'client_token';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<ComplaintDetails> getComplaintDetails(String complaintId) async {
    final String url = '${Constants.baseUrl1}/client/complaints/$complaintId';

    try {

      final token = await _getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Authentication token not found. Please log in.');
      }



      final response = await _dio.get(url,options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        },
      ),);

      if (response.statusCode == 200) {
        // The API response has the actual data nested under a 'data' key.
        return ComplaintDetails.fromJson(response.data['data']);
      } else {
        throw Exception(
            'Failed to load complaint details. Status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

}