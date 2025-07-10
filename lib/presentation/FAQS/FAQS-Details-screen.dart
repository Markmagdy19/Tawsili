import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/constants.dart';
import '../../domain/models/FAQ/FAQResponse.dart';
import '../resources/color_manager.dart';

class FAQDetailsScreen extends StatefulWidget {
  final int faqId;

  const FAQDetailsScreen({super.key, required this.faqId});

  @override
  _FAQDetailsScreenState createState() => _FAQDetailsScreenState();
}

class _FAQDetailsScreenState extends State<FAQDetailsScreen> {
  final Dio _dio = Dio();

  String _question = 'Loading...';
  List<String> _answers = [];
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchFAQData();
  }

  Future<void> _fetchFAQData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    try {
      final response = await _dio.get(
        '${Constants.baseUrl}/v1/client/faq?keyword&page',
      );
      if (response.statusCode == 200) {
        final faqResponse = FAQResponse.fromJson(response.data);
        final selectedFaq = faqResponse.data.faqs.firstWhere(
              (faq) => faq.id == widget.faqId,
          orElse: () => throw Exception('FAQ with ID ${widget.faqId} not found'),
        );

        setState(() {
          _question = selectedFaq.question;
          _answers = selectedFaq.answer.split('\n');
          _isLoading = false;
        });
        // Show the bottom sheet automatically after data is loaded
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showFeedbackBottomSheet();
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load data: ${response.statusCode}';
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
          _errorMessage = 'Server error: ${e.response?.statusCode ?? 'Unknown'}';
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
      isScrollControlled: true, // Allows the modal to take full height if needed
      backgroundColor: Colors.transparent, // To show the border radius of the container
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
              // The FeedbackBottomSheet will now appear automatically, so no need for a button here.
            ],
          ),
        ),
      ),
    );
  }
}

class FeedbackBottomSheet extends StatelessWidget {
  final int faqId; // To potentially send feedback related to this FAQ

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
          color: Colors.blue, // Blue border color
          width: 2.0, // Border width
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Make the column take minimum space
        children: [
          const SizedBox(height:10),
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
                      width:170,
                      height:55,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        print('User clicked Yes for FAQ ID: $faqId');
                        // You would typically send positive feedback to your API here
                        Navigator.pop(context); // Close the bottom sheet
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black87,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15.0),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon:  Icon(Icons.thumb_up_alt,color: ColorManager.white,size: 25,),
                      label: const Text('Yes'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: SizedBox(
                    width:170,
                    height:55,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        print('User clicked Not really for FAQ ID: $faqId');
                        // You would typically send negative feedback to your API here
                        Navigator.pop(context); // Close the bottom sheet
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
                      icon: const Icon(Icons.thumb_down_alt_outlined,size: 25,),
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
              mainAxisAlignment: MainAxisAlignment.center, // Center the row content
              mainAxisSize: MainAxisSize.min, // Make the row take minimum space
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
                const SizedBox(width: 8), // Add some spacing between text and icon
                // const Icon(Icons.arrow_upward, size: 16), // Upward arrow icon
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
                  // Handle navigation or content loading for similar questions
                  Navigator.pop(context); // Close the current bottom sheet
                  // Example: Navigator.push(context, MaterialPageRoute(builder: (context) => FAQDetailsScreen(faqId: someOtherFaqId)));
                },
              ),
              ListTile(
                title: Text(
                  'Another related question 2?',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                onTap: () {
                  // Handle navigation or content loading
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text(
                  'How to do something specific?',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                onTap: () {
                  // Handle navigation or content loading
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