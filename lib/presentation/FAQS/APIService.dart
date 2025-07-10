// import 'package:dio/dio.dart';
//
//
// class ApiService {
//   final Dio _dio = Dio();
//   final String _baseUrl = 'https://your-api-url.com'; // **Replace with your actual API base URL**
//
//   // Existing method for knowledge base (from previous request)
//   Future<KnowledgeBaseArticle> fetchKnowledgeBaseArticle() async {
//     try {
//       final response = await _dio.get('$_baseUrl/knowledge_base/article_id');
//       if (response.statusCode == 200) {
//         return KnowledgeBaseArticle.fromJson(response.data);
//       } else {
//         throw Exception('Failed to load article: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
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
//
//   // New method for fetching FAQ data
//   Future<FAQData> fetchFAQArticle() async {
//     try {
//       final response = await _dio.get('$_baseUrl/faq/some_faq_id'); // **Adjust endpoint**
//       if (response.statusCode == 200) {
//         return FAQData.fromJson(response.data);
//       } else {
//         throw Exception('Failed to load FAQ: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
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
//
//   // Example method to send feedback (thumbs up/down)
//   Future<void> sendFeedback(String faqId, bool isHelpful) async {
//     try {
//       final response = await _dio.post(
//         '$_baseUrl/faq/$faqId/feedback', // **Adjust endpoint**
//         data: {'is_helpful': isHelpful},
//       );
//       if (response.statusCode == 200) {
//         print('Feedback sent successfully: $isHelpful');
//       } else {
//         print('Failed to send feedback: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
//       print('Error sending feedback: $e');
//     }
//   }
// }
//
//
//
// class FAQData {
//   final MainFAQ mainFaq;
//   final List<SimilarQuestion> similarQuestions;
//
//   FAQData({required this.mainFaq, required this.similarQuestions});
//
//   factory FAQData.fromJson(Map<String, dynamic> json) {
//     return FAQData(
//       mainFaq: MainFAQ.fromJson(json['main_faq']),
//       similarQuestions: (json['similar_questions'] as List)
//           .map((i) => SimilarQuestion.fromJson(i))
//           .toList(),
//     );
//   }
// }
//
// class MainFAQ {
//   final String question;
//   final List<String> answerParagraphs;
//
//   MainFAQ({required this.question, required this.answerParagraphs});
//
//   factory MainFAQ.fromJson(Map<String, dynamic> json) {
//     return MainFAQ(
//       question: json['question'] as String,
//       answerParagraphs: List<String>.from(json['answer_paragraphs']),
//     );
//   }
// }
//
// class SimilarQuestion {
//   final String id;
//   final String question;
//   final String answer; // Assuming similar questions also have an answer for now
//
//   SimilarQuestion({required this.id, required this.question, required this.answer});
//
//   factory SimilarQuestion.fromJson(Map<String, dynamic> json) {
//     return SimilarQuestion(
//       id: json['id'] as String,
//       question: json['question'] as String,
//       answer: json['answer'] as String,
//     );
//   }
// }