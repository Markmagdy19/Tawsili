import 'package:dio/dio.dart';
import '../../app/constants.dart';
import '../../domain/models/knoweldge-base/knoweldge-base-details.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../resources/language/language_notifier.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(ref);
});


class ApiService {
  final Ref _ref;
  late final Dio _dio;
  static const String _tokenKey = 'client_token';

  ApiService(this._ref) {

    final String languageCode = _ref.read(localeProvider).languageCode;
    print('DEBUG: Current app language code: $languageCode');

    _dio = Dio(
      BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Accept-Language': languageCode,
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

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<KnowledgeBaseDetail> fetchKnowledgeBaseArticle(int id) async {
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
          return KnowledgeBaseDetail.fromJson(responseData['data']);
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