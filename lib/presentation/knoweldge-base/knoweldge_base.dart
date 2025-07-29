import 'package:flutter/material.dart';
import 'package:dio/dio.dart'; // Make sure Dio is imported
import '../../app/constants.dart';
import '../../domain/models/knoweldge-base/knoweldge-base-details.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart'; // Added PrettyDioLogger import
import 'package:shared_preferences/shared_preferences.dart';

import 'knoweldge-base-details-screen.dart'; // Import SharedPreferences



class KnowledgeBaseApiClient {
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


  Future<List<String>> getKnowledgeBaseTitles() async {

    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    try {
      final response = await _dio.get('${Constants.baseUrl1}/client/knowledge?page=1',
        options: Options(
            headers: {
              'Authorization':'Bearer $token'
            }
        ),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true && responseData.containsKey('data')) {
          final List<dynamic> knowledgeBaseList = responseData['data']['knowledge_base'];
          List<String> titles = [];
          for (var item in knowledgeBaseList) {
            if (item.containsKey('title')) {
              titles.add(item['title'] as String);
            }
          }
          return titles;
        } else {
          throw Exception('API error: ${responseData['message']}');
        }
      } else {
        throw Exception('Failed to load titles: Status code ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching knowledge base titles: $e');
      throw Exception('Failed to connect to the API or parse data: $e');
    }
  }

  Future<KnowledgeBaseDetail> getKnowledgeBaseDetail(int id) async {
    try {
      // Assuming your detail API endpoint is something like /v1/knowledge_base/{id}
      final response = await _dio.get('${Constants.baseUrl1}/client/knowledge?page=1/$id');

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true && responseData.containsKey('data')) {
          // Parse the 'data' map directly into your KnowledgeBaseDetail model
          return KnowledgeBaseDetail.fromJson(responseData['data']);
        } else {
          throw Exception('API error: ${responseData['message']}');
        }
      } else {
        throw Exception('Failed to load detail: Status code ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching knowledge base detail for ID $id: $e');
      throw Exception('Failed to connect to the API or parse detail data: $e');
    }
  }
}

class KnowledgeBaseScreen extends StatefulWidget {
  const KnowledgeBaseScreen({super.key});

  @override
  State<KnowledgeBaseScreen> createState() => _KnowledgeBaseScreenState();
}

class _KnowledgeBaseScreenState extends State<KnowledgeBaseScreen> {
  late Future<List<String>> _titlesFuture;
  final KnowledgeBaseApiClient _apiClient = KnowledgeBaseApiClient();

  @override
  void initState() {
    super.initState();
    _titlesFuture = _apiClient.getKnowledgeBaseTitles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Knowledge Base',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Type your question',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    // Handle search icon tap
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<String>>(
              future: _titlesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No knowledge base items found.'));
                } else {
                  // Data loaded successfully
                  final List<String> titles = snapshot.data!;
                  return ListView.separated(
                    itemCount: titles.length, // Use actual data count
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: Colors.white,
                    ),
                    itemBuilder: (context, index) {
                      return KnowledgeBaseListItem(title: titles[index], articleId: index + 1); // Pass the title and a dummy articleId
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class KnowledgeBaseListItem extends StatelessWidget {
  final String title;
  final int articleId; // Added articleId

  const KnowledgeBaseListItem({
    super.key,
    required this.title,
    required this.articleId, // Required articleId in constructor
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => KnowledgeBaseDetailsScreen(articleId: articleId),
          ),
        );
        debugPrint('Item tapped: $title'); // Debug print the tapped title
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title, // Use the passed title here
                style: TextStyle(
                  fontSize: 14.0,
                  color: ColorManager.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16.0,
              color: Colors.black54,
            ),
          ],
        ),
      ),
    );
  }
}