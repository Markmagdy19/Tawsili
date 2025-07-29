import 'package:dio/dio.dart';
import '../../app/constants.dart';
import '../../domain/models/knoweldge-base/knoweldge-base-details.dart'; // Assuming Constants.baseUrl is defined here
import 'package:pretty_dio_logger/pretty_dio_logger.dart'; // Added PrettyDioLogger import
import 'package:shared_preferences/shared_preferences.dart'; // Import SharedPreferences


class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      followRedirects: true,
      maxRedirects: 5,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Accept-Language': 'en', // Added Accept-Language header

      },
    ),
  )..interceptors.add(PrettyDioLogger( // Pretty Dio Logger added here
    requestHeader: true,
    requestBody: true,
    responseBody: true,
    responseHeader: false,
    error: true,
    compact: true,
    maxWidth: 90,
  ));

  static const String _tokenKey = 'client_token'; // Key for the client token

  // Helper method to retrieve the token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }




  Future<KnowledgeBaseDetail> fetchKnowledgeBaseArticle(int id) async { // Changed return type and added id parameter

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      final response = await _dio.get('${Constants.baseUrl1}/client/knowledge/$id',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
        }
      ));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true && responseData.containsKey('data')) {
          return KnowledgeBaseDetail.fromJson(responseData['data']); // Parse as KnowledgeBaseDetail
        } else {
          throw Exception('API error: ${responseData['message']}');
        }
      } else {
        throw Exception('Failed to load article: Status code ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching knowledge base article for ID $id: $e');
      throw Exception('Failed to connect to the API or parse article data: $e');
    }
  }
}