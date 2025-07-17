import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_html/flutter_html.dart'; // Only if your API returns HTML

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
    try {
      // Replace with your actual API endpoint
      final response = await dio.get('https://tawsili.gochauffeur.mobi/api/client/content?content_type=terms-and-conditions');

      if (response.statusCode == 200) {
        // Assuming your API returns a JSON object with a 'description' field
        setState(() {
          _policyText = response.data['data']['content']; // This is the change!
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
          data: _policyText, // Use Html widget if your API returns HTML
          // If your API returns plain text, just use Text widget:
          // child: Text(_policyText),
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