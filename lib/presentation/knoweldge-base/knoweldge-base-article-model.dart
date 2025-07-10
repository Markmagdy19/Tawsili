// import 'package:dio/dio.dart';
//
// class KnowledgeBaseArticle {
//   final String title;
//   final String? imageUrl; // Nullable if not always present
//   final List<ArticleSection> sections;
//
//   KnowledgeBaseArticle({
//     required this.title,
//     this.imageUrl,
//     required this.sections,
//   });
//
//   factory KnowledgeBaseArticle.fromJson(Map<String, dynamic> json) {
//     var sectionsList = json['sections'] as List;
//     List<ArticleSection> parsedSections = sectionsList
//         .map((sectionJson) => ArticleSection.fromJson(sectionJson))
//         .toList();
//
//     return KnowledgeBaseArticle(
//       title: json['title'] as String,
//       imageUrl: json['image_url'] as String?,
//       sections: parsedSections,
//     );
//   }
// }
//
// class ArticleSection {
//   final String heading;
//   final List<String> contentParagraphs;
//
//   ArticleSection({
//     required this.heading,
//     required this.contentParagraphs,
//   });
//
//   factory ArticleSection.fromJson(Map<String, dynamic> json) {
//     var contentList = json['content_paragraphs'] as List;
//     List<String> parsedContent =
//     contentList.map((paragraph) => paragraph.toString()).toList();
//
//     return ArticleSection(
//       heading: json['heading'] as String,
//       contentParagraphs: parsedContent,
//     );
//   }
// }
//
//
//
//
// class ApiService {
//   final Dio _dio = Dio();
//   final String _baseUrl = 'https://your-api-url.com'; // **Replace with your actual API base URL**
//
//   Future<KnowledgeBaseArticle> fetchKnowledgeBaseArticle() async {
//     try {
//       final response = await _dio.get('$_baseUrl/knowledge_base/article_id'); // **Adjust the endpoint as needed**
//       if (response.statusCode == 200) {
//         return KnowledgeBaseArticle.fromJson(response.data);
//       } else {
//         throw Exception('Failed to load article: ${response.statusCode}');
//       }
//     } on DioException catch (e) { // Use DioException for error handling
//       if (e.response != null) {
//         print('Dio error!');
//         print('STATUS: ${e.response?.statusCode}');
//         print('DATA: ${e.response?.data}');
//         print('HEADERS: ${e.response?.headers}');
//       } else {
//         print('Error sending request!');
//         print(e.message);
//       }
//       throw Exception('Failed to connect to API: $e');
//     }
//   }
// }