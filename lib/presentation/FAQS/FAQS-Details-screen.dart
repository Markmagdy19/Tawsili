// FAQS-Details-screen.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
// import 'package:shared_preferences/shared_preferences.dart'; // No longer directly needed here for token

import '../../app/constants.dart';

import '../Authentication/Login/auth_service-login.dart';
import '../resources/color_manager.dart';
import 'FAQS_model.dart';

class FAQDetailsScreen extends StatefulWidget {
  final int faqId;
  final int currentPage; // Add currentPage parameter

  const FAQDetailsScreen({super.key, required this.faqId, this.currentPage = 1}); // Initialize currentPage

  @override
  _FAQDetailsScreenState createState() => _FAQDetailsScreenState();
}

class _FAQDetailsScreenState extends State<FAQDetailsScreen> {
  static final Dio _dio = Dio(BaseOptions(
    followRedirects: true,
    maxRedirects: 5,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // 'User-Agent': 'YourApp/1.0.0 (iOS/Android)',
      // 'Accept-Encoding': 'gzip, deflate, br',
      // 'Connection': 'keep-alive',
      // 'Accept-Language': 'en-US,en;q=0.9',
      // 'Cache-Control': 'no-cache',
      // 'Pragma': 'no-cache',
      // 'Origin': Constants.baseUrl1, // Example, adjust if your app has different origins.
    },
  ));
  late final AuthService _authService; // Declare AuthService

  String _question = 'Loading...';
  List<String> _answers = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _authService = AuthService(_dio); // Initialize AuthService here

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
    _fetchFAQData();
  }

  Future<void> _fetchFAQData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      // Use AuthService to get the token
      final String? clientToken = await _authService.getToken();

      if (clientToken == null) {
        setState(() {
          _errorMessage = 'Client token not found. Please log in.';
          _isLoading = false;
        });
        return;
      }

      // Host header is often managed by Dio automatically based on the URL.
      // If you explicitly need it, you can add it, but it's often redundant.
      // final Uri baseUrlUri = Uri.parse(Constants.baseUrl1);
      // final String host = baseUrlUri.host;

      final response = await _dio.get(
        '${Constants.baseUrl1}/client/faqs?page=${widget.currentPage}', // Use widget.currentPage
        options: Options(
          headers: {
            // 'Host': host, // Can be removed as it's often automatic or part of BaseOptions
            'Authorization': 'Bearer $clientToken',
            'Content-Type': 'application/json',
            'Accept': 'application/json',// Authorization is dynamic, so it's set here
          },
        ),
      );

      print('API Response Status Code: ${response.statusCode}');
      print('API Response Data Type: ${response.data.runtimeType}');
      print('API Raw Response Data: ${response.data}');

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
          try {
            final selectedFaq = faqResponse.data.faqs.firstWhere(
                  (faq) => faq.id == widget.faqId,
              orElse: () => throw Exception('FAQ with ID ${widget.faqId} not found'),
            );

            setState(() {
              _question = selectedFaq.question;
              _answers = selectedFaq.answer.split('\n');
              _isLoading = false;
            });
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showFeedbackBottomSheet();
            });
          } catch (e) {
            setState(() {
              _errorMessage = e.toString();
              _isLoading = false;
            });
          }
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
          print('Dio Error Response Status: ${e.response?.statusCode}');
          print('Dio Error Response Headers: ${e.response?.headers}');
          print('Dio Error Response Data: ${e.response?.data}');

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
      print('Dio error: $e');
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred: $e';
        _isLoading = false;
      });
      print('General error: $e');
    }
  }

  void _showFeedbackBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FeedbackBottomSheet(faqId: widget.faqId);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_errorMessage, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchFAQData,
              child: const Text('Retry'),
            ),
          ],
        ),
      )
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _question,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20),
              ..._answers.map((answer) => Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: Text(
                  answer.trim(),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

class FeedbackBottomSheet extends StatelessWidget {
  final int faqId;

  const FeedbackBottomSheet({super.key, required this.faqId});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
        border: Border.all(
          color: Colors.blue,
          width: 2.0,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Text(
            'Was this response helpful?',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: ColorManager.blue,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: SizedBox(
                    width: 170,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        print('User clicked Yes for FAQ ID: $faqId');
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(Icons.thumb_up_alt, color: ColorManager.white, size: 25),
                      label: const Text('Yes'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: SizedBox(
                    width: 170,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        print('User clicked Not really for FAQ ID: $faqId');
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        side: const BorderSide(color: Colors.black),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.thumb_down_alt_outlined, size: 25),
                      label: const Text('Not really'),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ExpansionTile(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'More similar questions',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.normal,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
            tilePadding: EdgeInsets.zero,
            children: <Widget>[
              ListTile(
                title: Text(
                  'Another related question 1?',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text(
                  'Another related question 2?',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text(
                  'How to do something specific?',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}