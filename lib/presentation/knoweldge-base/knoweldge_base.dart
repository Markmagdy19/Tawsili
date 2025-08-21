// knoweldge_base.dart
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/constants.dart';
import '../../domain/models/knoweldge-base/knoweldge-base-details.dart';
import '../resources/color_manager.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../resources/language/language_notifier.dart';
import 'knoweldge-base-details-screen.dart';

// Provider for the KnowledgeBaseApiClient
final knowledgeBaseApiClientProvider = Provider<KnowledgeBaseApiClient>((ref) {
  return KnowledgeBaseApiClient(ref);
});

class KnowledgeBaseApiClient {
  final Ref _ref;
  late final Dio _dio;
  static const String _tokenKey = 'client_token';

  KnowledgeBaseApiClient(this._ref) {
    _dio = Dio(
      BaseOptions(
        followRedirects: true,
        maxRedirects: 5,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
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

  Future<List<String>> getKnowledgeBaseTitles() async {
    final token = await _getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found. Please log in.');
    }

    // Get the current language code from the localeProvider
    final String languageCode = _ref.read(localeProvider).languageCode;
    print('DEBUG: Current app language code: $languageCode');

    try {
      final response = await _dio.get('${Constants.baseUrl1}/client/knowledge?page=1',
        options: Options(
            headers: {
              'Authorization':'Bearer $token',
              'Accept-Language': languageCode, // Use the dynamic language code here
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
    // Get the current language code from the localeProvider
    final String languageCode = _ref.read(localeProvider).languageCode;
    print('DEBUG: Current app language code: $languageCode');

    try {
      final response = await _dio.get(
        '${Constants.baseUrl1}/client/knowledge?page=1/$id',
        options: Options(
          headers: {
            'Accept-Language': languageCode, // Use the dynamic language code here
          },
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = response.data;
        if (responseData['status'] == true && responseData.containsKey('data')) {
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

class KnowledgeBaseScreen extends ConsumerStatefulWidget {
  const KnowledgeBaseScreen({super.key});

  @override
  ConsumerState<KnowledgeBaseScreen> createState() => _KnowledgeBaseScreenState();
}

class _KnowledgeBaseScreenState extends ConsumerState<KnowledgeBaseScreen> {
  late Future<List<String>> _titlesFuture;
  late final KnowledgeBaseApiClient _apiClient;

  @override
  void initState() {
    super.initState();
    // Read the client from the provider
    _apiClient = ref.read(knowledgeBaseApiClientProvider);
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
                  final List<String> titles = snapshot.data!;
                  return ListView.separated(
                    itemCount: titles.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: Colors.white,
                    ),
                    itemBuilder: (context, index) {
                      return KnowledgeBaseListItem(title: titles[index], articleId: index + 1);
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
  final int articleId;

  const KnowledgeBaseListItem({
    super.key,
    required this.title,
    required this.articleId,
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
        debugPrint('Item tapped: $title');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14.0,
                  color: ColorManager.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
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