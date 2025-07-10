import 'package:dio/dio.dart';
import '../../app/constants.dart';
import '../../domain/models/knoweldge-base/knoweldge-base-details.dart'; // Assuming Constants.baseUrl is defined here

class ApiService {
  final Dio _dio = Dio();

  Future<KnowledgeBaseDetail> fetchKnowledgeBaseArticle(int id) async { // Changed return type and added id parameter
    try {
      final response = await _dio.get('${Constants.baseUrl}/v1/knowledge_base/$id');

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