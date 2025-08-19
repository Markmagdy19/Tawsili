import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../../app/constants.dart';

class TermsPrivacyPolicyScreen extends StatefulWidget {
  const TermsPrivacyPolicyScreen({super.key});

  @override
  State<TermsPrivacyPolicyScreen> createState() => _TermsPrivacyPolicyScreenState();
}

class _TermsPrivacyPolicyScreenState extends State<TermsPrivacyPolicyScreen> {
  String _policyText = 'Loading...';
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchPolicyText();
  }

  Future<void> _fetchPolicyText() async {
    final dio = Dio();
    dio.interceptors.add(PrettyDioLogger(
      requestHeader: true,
      requestBody: true,
      responseBody: true,
      responseHeader: false,
      error: true,
      compact: true,
      maxWidth: 90,
    ));

    try {
      final response = await dio.get('${Constants.baseUrl1}/client/content?content_type=terms-and-conditions');

      if (response.statusCode == 200) {
        final content = response.data['data']['content'];
        setState(() {
          // Check if content is null before assigning it
          _policyText = content ?? 'No terms and conditions found.';
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load policy: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } on DioException catch (e) {
      setState(() {
        _errorMessage = 'Error fetching policy: ${e.message}';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred: $e';
        _isLoading = false;
      });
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
        title: const Text('Terms & Privacy Policy',style: TextStyle(fontSize: 25,fontWeight: FontWeight.w600),),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _errorMessage,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Html(
          data: _policyText,
          style: {
            "body": Style(
              fontSize: FontSize(16.0),
              lineHeight: LineHeight(1.5),
            ),
          },
        ),
      ),
    );
  }
}