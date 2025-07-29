// FAQS.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
// import 'package:shared_preferences/shared_preferences.dart'; // No longer directly needed here for token
import '../Authentication/Login/auth_service-login.dart';
import '../resources/color_manager.dart';
import 'FAQS-Details-screen.dart';
import '../../app/constants.dart';
import 'FAQS_model.dart';


class FAQSScreen extends StatefulWidget {
  const FAQSScreen({super.key});

  @override
  State<FAQSScreen> createState() => _FAQSScreenState();
}

class _FAQSScreenState extends State<FAQSScreen> {
  // Initialize Dio with BaseOptions including common headers
  static final Dio _dio = Dio(BaseOptions(
    followRedirects: true,
    maxRedirects: 5,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // Add other common headers here
      // 'User-Agent': 'YourApp/1.0.0 (iOS/Android)',
      // 'Accept-Encoding': 'gzip, deflate, br',
      // 'Connection': 'keep-alive',
      // 'Accept-Language': 'en-US,en;q=0.9',
      // 'Cache-Control': 'no-cache',
      // 'Pragma': 'no-cache',
      // 'Origin' header is often dynamic and might be better added per request if needed
      // but for consistency, adding it here. Be mindful if your app has different origins.
      // 'Origin': Constants.baseUrl1,
    },
  ));

  late final AuthService _authService;

  List<FAQ> _faqs = [];
  bool _isLoading = true;
  String _errorMessage = '';
  int _currentPage = 1;
  int _lastPage = 1;

  @override
  void initState() {
    super.initState();
    _authService = AuthService(_dio);

    _dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: false,
      ),
    );
    _fetchFAQs();
  }

  Future<void> _fetchFAQs() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final String? clientToken = await _authService.getToken();

      if (clientToken == null) {
        setState(() {
          _errorMessage = 'Client token not found. Please log in.';
          _isLoading = false;
        });
        return;
      }

      // Headers are now largely managed by BaseOptions,
      // only specific ones like Authorization might need to be overridden or added
      // directly in the request options if not static for all requests.
      // Here, Authorization is dynamic, so it's added here.
      final response = await _dio.get(
        '${Constants.baseUrl1}/client/faqs?page=$_currentPage',
        options: Options(
          headers: {
            'Authorization': 'Bearer $clientToken',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            // Note: 'Host' is typically handled by Dio automatically based on the URL.
            // If you explicitly need it, you can add it, but it's often redundant.
            // 'Host': Uri.parse(Constants.baseUrl1).host, // Example if you still need it
          },
        ),
      );

      if (response.statusCode == 200) {
        dynamic responseData = response.data;

        if (responseData is String) {
          try {
            responseData = jsonDecode(responseData);
          } on FormatException catch (e) {
            setState(() {
              _errorMessage = 'Failed to decode API response to JSON. FormatException: $e.\nRaw response starts with: "${response.data?.substring(0, response.data.length > 200 ? 200 : response.data.length)}..."';
              _isLoading = false;
            });
            return;
          } catch (e) {
            setState(() {
              _errorMessage = 'Failed to decode API response string to JSON: $e. Raw: ${response.data}';
              _isLoading = false;
            });
            return;
          }
        }

        if (responseData is Map<String, dynamic>) {
          final faqResponse = FAQResponse.fromJson(responseData);
          setState(() {
            _faqs = faqResponse.data.faqs;
            _lastPage = faqResponse.data.pagination.lastPage;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = 'Unexpected API response format. Expected JSON Map, got: ${responseData.runtimeType}. Raw: ${response.data}';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to load data: ${response.statusCode}. Raw: ${response.data}';
          _isLoading = false;
        });
      }
    } on DioException catch (e) {
      setState(() {
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.sendTimeout) {
          _errorMessage = 'Connection timed out. Please check your internet.';
        } else if (e.response != null) {
          if (e.response?.statusCode == 401) {
            _errorMessage = 'Unauthorized: Invalid or expired token. Please log in again.';
          } else {
            String details = 'No details available';
            if (e.response?.data is Map) {
              details = (e.response?.data['message']?.toString() ?? e.response?.data.toString())!;
            } else if (e.response?.data != null) {
              details = e.response!.data.toString();
            }
            _errorMessage = 'Server error: ${e.response?.statusCode ?? 'Unknown'}. Details: $details';
          }
        } else {
          _errorMessage = 'Network error: ${e.message}';
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred: $e';
        _isLoading = false;
      });
    }
  }

  void _goToNextPage() {
    if (_currentPage < _lastPage) {
      setState(() {
        _currentPage++;
      });
      _fetchFAQs();
    }
  }

  void _goToPreviousPage() {
    if (_currentPage > 1) {
      setState(() {
        _currentPage--;
      });
      _fetchFAQs();
    }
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
          'FAQS',
          style: TextStyle(
              fontSize: 25, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),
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
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: Colors.blue),
                  onPressed: () {
                    // Handle search icon tap
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.0),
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
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage.isNotEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_errorMessage, textAlign: TextAlign.center),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _fetchFAQs,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
                : ListView.separated(
              itemCount: _faqs.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: Colors.white,
              ),
              itemBuilder: (context, index) {
                final faq = _faqs[index];
                return FAQSListItem(
                  faqId: faq.id,
                  questionText: faq.question,
                  currentPage: _currentPage, // Pass currentPage here
                );
              },
            ),
          ),
          // Pagination Controls
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _currentPage > 1 ? _goToPreviousPage : null,
                  child: const Text('Previous'),
                ),
                Text('Page $_currentPage of $_lastPage'),
                ElevatedButton(
                  onPressed: _currentPage < _lastPage ? _goToNextPage : null,
                  child: const Text('Next'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FAQSListItem extends StatelessWidget {
  final int faqId;
  final String questionText;
  final int currentPage; // Add currentPage to FAQSListItem

  const FAQSListItem({super.key, required this.faqId, required this.questionText, required this.currentPage}); // Update constructor

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FAQDetailsScreen(faqId: faqId, currentPage: currentPage), // Pass currentPage
          ),
        );
        debugPrint('Item tapped! FAQ ID: $faqId');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                questionText,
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