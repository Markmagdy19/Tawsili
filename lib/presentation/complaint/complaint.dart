import 'dart:convert'; // Import for JSON decoding
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import '../../domain/models/Message/Message.dart'; // Ensure this path is correct
import '../chat/Bubble_message.dart'; // Ensure this path is correct
import 'api_service.dart'; // Ensure this path is correct for ApiServicee
import '../base/Navigation_Bottom/navigation_bottom.dart';
import 'complaint_chat/Api services.dart';
import 'complaint_details/complain_details.dart';
import 'curves&edges.dart'; // Ensure this path is correct for TCustomCurvedEdges, TopCurvedEdgesClipper, TCustomIndicatorPainter, TSelectedCategoryPainter
import '../resources/color_manager.dart';

class ComplaintSupportScreen extends StatefulWidget {
  const ComplaintSupportScreen({super.key});

  @override
  _ComplaintSupportScreenState createState() => _ComplaintSupportScreenState();
}

class _ComplaintSupportScreenState extends State<ComplaintSupportScreen>
    with SingleTickerProviderStateMixin {

  int _currentIndex = 0; // For Bottom Navigation Bar
  int _selectedIndex = 0; // For Complaint/Chat Tabs

  // For Complaint Form
  // Removed _serviceTypeController
  final TextEditingController _subscriptionIdController =
  TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  String? _selectedComplainAbout;
  String? _selectedServiceType; // New state variable for Service Type
  final TextEditingController _descriptionController = TextEditingController();
  List<PlatformFile> _selectedFiles = [];
  bool _isSubmitButtonEnabled = false;
  bool _isLoading = false;
  final ApiServicee _apiService = ApiServicee();

  // For Chat Screen
  final List<Message> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final MessageService _messageService = MessageService();
  String? _socketUrl;
  PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);

    // Listeners for Complaint Form
    // Removed listener for _serviceTypeController
    _subscriptionIdController.addListener(_checkFormValidity);
    _subjectController.addListener(_checkFormValidity);
    _descriptionController.addListener(_checkFormValidity);
    // No need to add listener for _selectedComplainAbout as its change is handled by setState in _buildDropdownField

    // Initialize chat history and WebSocket connection if starting on chat tab
    if (_selectedIndex == 1) {
      _loadChatHistoryAndConnectWebSocket();
    }
  }

  @override
  void dispose() {
    // _serviceTypeController.dispose(); // Removed dispose for serviceTypeController
    _subscriptionIdController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    _textController.dispose();
    _messageService.disconnectWebSocket();
    _pageController.dispose();
    super.dispose();
  }

  // --- Complaint Form Logic ---
  void _checkFormValidity() {
    setState(() {
      _isSubmitButtonEnabled =
          _selectedServiceType != null && // Updated condition for service type
              _subscriptionIdController.text.isNotEmpty &&
              _subjectController.text.isNotEmpty &&
              _selectedComplainAbout != null &&
              _descriptionController.text.isNotEmpty;
    });
  }

  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'],
      );

      if (result != null) {
        setState(() {
          _selectedFiles = result.files;
        });
      }
      _checkFormValidity();
    } catch (e) {
      print('Error picking files: $e');
      _showSnackBar('Error picking files: $e', isError: true);
    }
  }

  // Helper to map complainAbout string to a category ID
  int _getCategoryId(String complainAbout) {
    // !!! IMPORTANT !!!
    // Replace these placeholder IDs with the actual valid category IDs
    // provided by your backend API documentation.
    switch (complainAbout) {
      case 'Billing Issue':
        return 1; // Example: Replace with actual ID for Billing Issue
      case 'Service Interruption':
        return 1; // Example: Replace with actual ID for Service Interruption
      case 'Technical Support':
        return 1; // Example: Replace with actual ID for Technical Support
      case 'Other':
        return 1; // Example: Replace with actual ID for Other
      default:
        return 1; // Default or error category, ensure this is a valid fallback or handle error
    }
  }


  Future<void> _submitComplaint() async {
    if (!_isSubmitButtonEnabled || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // !!! IMPORTANT !!!
      // For 'subscription_type', you need to use a value explicitly
      // expected by your backend API. It is likely NOT "Private Car Service"
      // as plain text. It could be an enum value, an ID, or a specific string.
      // Consult your API documentation or backend developer.
      // final String actualSubscriptionType = "private_car_service_enum_value_or_id"; // REPLACE THIS PLACEHOLDER

      final Map<String, dynamic> complaintData = {
        'subscription_type': _selectedServiceType, // Use the selected service type
        'subscription_id': _subscriptionIdController.text,
        'subject': _subjectController.text,
        'category_id': _getCategoryId(_selectedComplainAbout!),
        'description': _descriptionController.text,
      };

      final response = await _apiService.submitComplaint(
        complaintData: complaintData,
        attachments: _selectedFiles,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Complaint submitted successfully!');
        print('Response Status: ${response.statusCode}');
        print('Response Data: ${response.data}');

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (context) => ComplaintConfirmationScreen(
                complaintDetails: complaintData,
              ),
            ),
          );
        }
        _showSnackBar('Complaint submitted successfully!');
      } else {
        print('API returned status code: ${response.statusCode}');
        print('Response Data: ${response.data}');
        _showSnackBar(
          'Failed to submit complaint. Status: ${response.statusCode}',
          isError: true,
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'Error submitting complaint: ';
      if (e.response != null) {
        errorMessage +=
        'Server responded with status ${e.response!.statusCode}.';
        if (e.response!.data != null) {
          errorMessage += ' Data: ${e.response!.data}';
          print('DioException Response Status: ${e.response!.statusCode}');
          print('DioException Response Data: ${e.response!.data}');
        }
      } else {
        errorMessage +=
        'No response from server. Check your internet connection or API URL.';
      }
      print(errorMessage);
      _showSnackBar(errorMessage, isError: true);
    } catch (e) {
      print('An unexpected error occurred during complaint submission: $e');
      _showSnackBar('An unexpected error occurred: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // --- Chat Screen Logic ---
  Future<void> _loadChatHistoryAndConnectWebSocket() async {
    try {
      final List<Message> history = await _messageService.getChatHistory();
      setState(() {
        _messages.clear();
        _messages.addAll(history);
      });
    } catch (e) {
      print('Error loading chat history: $e');
    }

    const String senderName = 'Mark';
    try {
      _socketUrl = await _messageService.initiateChat(senderName);
      if (_socketUrl != null) {
        _messageService.connectWebSocket(_socketUrl!, (message) {
          _handleIncomingWebSocketMessage(message);
        });
      }
    } catch (e) {
      print('Error initializing chat and WebSocket: $e');
    }
  }

  void _handleIncomingWebSocketMessage(dynamic message) {
    try {
      final decodedMessage = jsonDecode(message);

      final int timestamp =
          decodedMessage['timestamp'] ?? DateTime.now().millisecondsSinceEpoch;
      final DateTime messageTime = DateTime.fromMillisecondsSinceEpoch(
        timestamp,
      );
      final String formattedTime =
          '${messageTime.hour % 12 == 0 ? 12 : messageTime.hour % 12}:${messageTime.minute.toString().padLeft(2, '0')} ${messageTime.hour < 12 ? 'Am' : 'Pm'}';

      final incomingMessage = Message(
        text: decodedMessage['content'] ?? 'No text',
        time: formattedTime,
        isSender: !(decodedMessage['is_agent'] ?? false),
        senderName: decodedMessage['name_from'] ?? 'Support',
      );
      setState(() {
        _messages.add(incomingMessage);
      });
    } catch (e) {
      print('Error decoding WebSocket message: $e');
    }
  }

  void _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    final String senderName = 'Mark';

    setState(() {
      _messages.add(
        Message(
          text: text,
          time:
          '${DateTime.now().hour % 12 == 0 ? 12 : DateTime.now().hour % 12}:${DateTime.now().minute.toString().padLeft(2, '0')} ${DateTime.now().hour < 12 ? 'Am' : 'Pm'}',
          isSender: true,
          senderName: senderName,
        ),
      );
    });
    _textController.clear();

    if (_socketUrl != null) {
      final messageToSend = jsonEncode({
        'content': text,
        'name_from': senderName,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'is_agent': false,
      });
      _messageService.sendMessageViaWebSocket(messageToSend);
    } else {
      print('WebSocket not connected. Message not sent.');
    }
  }

  // --- General UI Helpers ---
  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onTabTapped(int index) {
    if (_selectedIndex == index) return;

    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );

    // Initialize chat when switching to chat tab
    if (index == 1 && _socketUrl == null) {
      _loadChatHistoryAndConnectWebSocket();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Column(
          children: [
            ComplaintHeaderSection(
              selectedIndex: _selectedIndex,
              onTabTapped: _onTabTapped,
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                  if (index == 1 && _socketUrl == null) {
                    _loadChatHistoryAndConnectWebSocket();
                  }
                },
                children: [_buildComplaintForm(), _buildChatScreen()],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBottom(
        selectedIndex: _currentIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }


  Widget _buildComplaintForm() {
    return ClipPath(
      clipper: TCustomCurvedEdges(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 23.0, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDropdownFieldWithIcon( // Changed to new dropdown with icon
              'Service Type',
              [
                'car',
                'university',
                'school',
              ],
              _selectedServiceType,
                  (val) {
                setState(() => _selectedServiceType = val);
                _checkFormValidity();
              },
              hintText: 'Select your Service Type',
              suffixIconPath: "assets/images/png/Group 7.png", // Icon for service type
            ),
            const SizedBox(height: 15),
            _buildTextFieldWithLabel(
              'Subscription ID No.',
              'T2NJOES#',
              controller: _subscriptionIdController,
              suffixIconPath: "assets/images/png/id.png",
            ),
            const SizedBox(height: 15),
            _buildTextFieldWithLabel(
              'Subject',
              'Write your Subject',
              controller: _subjectController,
            ),
            const SizedBox(height: 15),
            _buildDropdownField(
              'Complain About',
              [
                'Billing Issue',
                'Service Interruption',
                'Technical Support',
                'Other',
              ],
              _selectedComplainAbout,
                  (val) {
                setState(() => _selectedComplainAbout = val);
                _checkFormValidity();
              },
              hintText: 'Select your Complaint About',
            ),
            const SizedBox(height: 15),
            _buildTextFieldWithLabel(
              'Description',
              'Write your Complaint Description',
              controller: _descriptionController,
              maxLines: 5,
            ),
            const SizedBox(height: 15),
            _buildAttachmentsField(),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed:
                (_isSubmitButtonEnabled && !_isLoading)
                    ? _submitComplaint
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  (_isSubmitButtonEnabled && !_isLoading)
                      ? const Color(0xFF1976D2)
                      : Colors.grey,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 60,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child:
                _isLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Text(
                  'Submit My Complaint',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildChatScreen() {
    return ClipPath(
      clipper: TopCurvedEdgesClipper(radius: 40.0),
      child: Container(
        color: Colors.transparent,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Today',
                    style: TextStyle(color: Colors.black, fontSize: 14),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8.0),
                itemCount: _messages.length,
                itemBuilder: (BuildContext context, int index) {
                  final message = _messages[index];
                  return MessageBubble(message: message);
                },
              ),
            ),
            _buildTextComposer(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFieldWithLabel(
      String label,
      String hintText, {
        TextEditingController? controller,
        String? suffixIconPath,
        int maxLines = 1,
        double iconSize = 20,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              hintText: hintText,
              hintStyle: const TextStyle(color: Colors.black54),
              border: InputBorder.none,
              suffixIcon:
              suffixIconPath != null
                  ? Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Image.asset(
                  suffixIconPath,
                  width: iconSize,
                  height: iconSize,
                  color: Colors.black,
                ),
              )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(
      String label,
      List<String> options,
      String? selectedValue,
      ValueChanged<String?> onChanged, {
        String? hintText,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedValue,
              hint: Text(
                hintText ?? 'Select an option',
                style: const TextStyle(color: Colors.black54),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: Colors.black54,
              ),
              onChanged: onChanged,
              items:
              options
                  .map(
                    (val) => DropdownMenuItem(
                  value: val,
                  child: Text(
                    val,
                    style: const TextStyle(color: Colors.black87),
                  ),
                ),
              )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  // New Widget for Dropdown with an optional suffix icon
  Widget _buildDropdownFieldWithIcon(
      String label,
      List<String> options,
      String? selectedValue,
      ValueChanged<String?> onChanged, {
        String? hintText,
        String? suffixIconPath, // Added suffixIconPath
        double iconSize = 20,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedValue,
              hint: Text(
                hintText ?? 'Select an option',
                style: const TextStyle(color: Colors.black54),
              ),
              icon: suffixIconPath != null // Use the provided icon if available
                  ? Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Image.asset(
                  suffixIconPath,
                  width: iconSize,
                  height: iconSize,
                  color: Colors.black,
                ),
              )
                  : const Icon(
                Icons.keyboard_arrow_down,
                color: Colors.black54,
              ),
              onChanged: onChanged,
              items:
              options
                  .map(
                    (val) => DropdownMenuItem(
                  value: val,
                  child: Text(
                    val,
                    style: const TextStyle(color: Colors.black87),
                  ),
                ),
              )
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildAttachmentsField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Attachments',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickFiles,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 12.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _selectedFiles.isEmpty
                        ? 'Complaint Attachments'
                        : _selectedFiles.map((f) => f.name).join(', '),
                    style: TextStyle(
                      color:
                      _selectedFiles.isEmpty
                          ? Colors.black54
                          : Colors.black,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const Icon(Icons.cloud_upload_outlined, color: Colors.black54),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextComposer() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(30),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        onSubmitted: _handleSubmitted,
                        decoration: const InputDecoration(
                          hintText: 'Type here...',
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(color: Colors.black),
                        textAlign: TextAlign.left,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => print('Attachment icon pressed'),
                      child: Image.asset(
                        'assets/images/png/upload-one.png',
                        height: 24,
                        width: 24,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              padding: const EdgeInsets.all(10),
              child: GestureDetector(
                onTap: () => _handleSubmitted(_textController.text),
                child: Image.asset(
                  'assets/images/png/send.png',
                  height: 20,
                  width: 20,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ComplaintHeaderSection extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabTapped;

  const ComplaintHeaderSection({
    super.key,
    required this.selectedIndex,
    required this.onTabTapped,
  });

  @override
  Widget build(BuildContext context) {
    const double headerHeight = 200.0;
    return SizedBox(
      height: headerHeight,
      child: Stack(
        children: [
          CustomPaint(
            size: Size(MediaQuery.of(context).size.width, headerHeight),
            painter: HeaderCurvePainter(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15.0, 30.0, 42.0, 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.black,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Complaint & Support',
                      style: TextStyle(
                        color: ColorManager.darkGray,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.only(left: 20.0),
                  child: Text(
                    'Help & Support.',
                    style: TextStyle(color: Colors.black, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SizedBox(
              height: 50,
              child: Row(
                mainAxisAlignment: selectedIndex == 1
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (selectedIndex == 0)
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.5,
                      child: _buildTab(
                        isSelected: true,
                        onTap: () => onTabTapped(0),
                        iconPath: 'assets/images/png/file-dislike.png',
                        boldLabel: 'Complaint',
                        selectedColor: ColorManager.blue,
                      ),
                    )
                  else
                    Expanded(
                      child: _buildTab(
                        isSelected: false,
                        onTap: () => onTabTapped(0),
                        iconPath: 'assets/images/png/file-dislike.png',
                        boldLabel: 'Complaint',
                        selectedColor: ColorManager.blue,
                      ),
                    ),
                  const SizedBox(width: 0),
                  if (selectedIndex == 1)
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.5,
                      child: _buildTab(
                        isSelected: true,
                        onTap: () => onTabTapped(1),
                        iconPath: 'assets/images/png/headset.png',
                        label: '',
                        boldLabel: 'Chat',
                        selectedColor: ColorManager.blue,
                      ),
                    )
                  else
                    Expanded(
                      child: _buildTab(
                        isSelected: false,
                        onTap: () => onTabTapped(1),
                        iconPath: 'assets/images/png/headset.png',
                        label: '',
                        boldLabel: 'Chat',
                        selectedColor: ColorManager.blue,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildTab(
      {required bool isSelected,
        required VoidCallback onTap,
        required String iconPath,
        String label = '',
        required String boldLabel,
        required Color selectedColor,
      }) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: isSelected
            ? TCustomIndicatorPainter()
            : TSelectedCategoryPainter(isCategorySelected: isSelected),
        child: SizedBox(
          height: 70,
          child: isSelected
              ? Padding(
            padding: const EdgeInsets.only(left: 50.0,top: 8,right: 10.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 0.0),
                  child: Image.asset(iconPath,
                      color: isSelected ? selectedColor : Colors.black,
                      width: 40,
                      height: 40),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: label, style: TextStyle(fontSize: 16,
                            color: isSelected ? selectedColor : Colors
                                .black)),
                        TextSpan(text: boldLabel, style: TextStyle(fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? selectedColor : Colors
                                .black)),
                      ],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )
              : Padding(
            padding: const EdgeInsets.only(right: 30.0,left:15 ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(iconPath,
                    color: isSelected ? selectedColor : Colors.black,
                    width: 40,
                    height: 40),
                const SizedBox(width: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: label,
                          style: TextStyle(fontSize: 14,
                              color: isSelected ? selectedColor : Colors
                                  .black)),
                      TextSpan(text: boldLabel,
                          style: TextStyle(fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? selectedColor : Colors
                                  .black)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}