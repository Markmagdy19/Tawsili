// complaint.dart

import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/complaint/support/support_screen.dart';

import '../../domain/models/Message/Message.dart';
import '../Authentication/Login/auth_service-login.dart';
import '../Historical Data & Reports/Historical_data_screen.dart';
import '../Home/Home_screen.dart';
import '../Notifications/Notification_screen.dart';
import '../chat/Bubble_message.dart';
import '../profile_setup/profile_setup/profile_side_menu.dart';
import 'api_service.dart';
import '../base/Navigation_Bottom/navigation_bottom.dart';
import 'complaint_chat/Api services.dart'; // Correct import for MessageService
import 'complaint_details/complain_details.dart';
import 'curves&edges.dart';
import '../resources/color_manager.dart';



class ComplaintSupportScreen extends ConsumerStatefulWidget {
  const ComplaintSupportScreen({super.key});

  @override
  _ComplaintSupportScreenState createState() => _ComplaintSupportScreenState();
}

class _ComplaintSupportScreenState extends ConsumerState<ComplaintSupportScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 3;
  int _selectedIndex = 0;

  final TextEditingController _subscriptionIdController =
  TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  String? _selectedComplainAbout;
  String? _selectedServiceType;
  final TextEditingController _descriptionController = TextEditingController();
  List<PlatformFile> _selectedFiles = [];
  bool _isSubmitButtonEnabled = false;
  bool _isLoading = false;
  final ApiServicee _apiService =
  ApiServicee(); // This is a different service from MessageService

  // New state variables for fetching categories from the API
  List<Map<String, dynamic>> _complaintCategories = [];
  bool _isLoadingCategories = true;

  final List<Message> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final MessageService _messageService = MessageService();

  String? _socketUrl;
  String? _socketChannel;

  PageController _pageController = PageController();

  String _userName = "User"; // A default name

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
    _subscriptionIdController.addListener(_checkFormValidity);
    _subjectController.addListener(_checkFormValidity);
    _descriptionController.addListener(_checkFormValidity);

    _fetchComplaintCategories();
    _fetchUserName();
  }

  Future<void> _fetchUserName() async {
    final userProfile = ref.read(userProfileProvider);
    userProfile.when(
      data: (user) {
        if (mounted) {
          setState(() {
            _userName = user?.first_name ?? "User";
          });
        }
      },
      loading: () => print("Loading user name..."),
      error: (err, stack) => print("Error fetching user name: $err"),
    );
  }

  Future<void> _fetchComplaintCategories() async {
    try {
      final categories = await _messageService.fetchComplaintCategories();
      setState(() {
        _complaintCategories = categories;
        _isLoadingCategories = false;
      });
    } catch (e) {
      print('Error fetching categories: $e');
      setState(() {
        _isLoadingCategories = false;
      });
      _showSnackBar('Failed to load complaint categories.', isError: true);
    }
  }

  @override
  void dispose() {
    _subscriptionIdController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    _textController.dispose();
    _messageService.disconnectWebSocket();
    _pageController.dispose();
    super.dispose();
  }

  void _checkFormValidity() {
    setState(() {
      _isSubmitButtonEnabled = _selectedServiceType != null &&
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

  int? _getCategoryId(String complainAbout) {
    final category = _complaintCategories.firstWhere(
          (cat) => cat['title'] == complainAbout,
      orElse: () => {},
    );
    return category['id'] as int?;
  }

  Future<void> _submitComplaint() async {
    if (!_isSubmitButtonEnabled || _isLoading) return;

    final int? categoryId = _getCategoryId(_selectedComplainAbout!);
    if (categoryId == null) {
      _showSnackBar('Selected complaint category is invalid.', isError: true);
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final Map<String, dynamic> complaintData = {
        'subscription_type': _selectedServiceType,
        'subscription_id': _subscriptionIdController.text,
        'subject': _subjectController.text,
        'category_id': categoryId,
        'description': _descriptionController.text,
      };

      final response = await _apiService.submitComplaint(
        complaintData: complaintData,
        attachments: _selectedFiles,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ComplaintConfirmationScreen(
                complaintDetails: complaintData,
              ),
            ),
          );
        }
        _showSnackBar('Complaint submitted successfully!');
      } else {
        _showSnackBar(
          'Failed to submit complaint. Status: ${response.statusCode}',
          isError: true,
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'Error submitting complaint: ${e.response?.data ?? e.message}';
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
        text: decodedMessage['content'] ?? 'Welcome Sir, How Can I Help ?',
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

  Future<void> _initiateChatIfNeeded() async {
    if (_socketUrl == null || _socketChannel == null) {

      print('WebSocket not connected. Attempting to initiate chat...');
      try {
        final Map<String, String> chatData = await _messageService.initiateChat(_userName);
        _socketUrl = chatData['socket_url'];
        _socketChannel = chatData['socket_channel'];

        if (_socketUrl != null && _socketChannel != null) {
          _messageService.connectWebSocket(_socketUrl!, _socketChannel!, (message) {
            _handleIncomingWebSocketMessage(message);
          });
          print('Chat initiated and WebSocket connected successfully.');
        } else {
          throw Exception('Failed to get socket URL or channel.');
        }
      } catch (e) {
        print('Error initiating chat: $e');
        _showSnackBar('Error connecting to chat: $e', isError: true);
        rethrow; // Rethrow to be caught by the calling function
      }
    }
  }

  void _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    try {
      await _initiateChatIfNeeded();
    } catch (e) {
      return;
    }

    setState(() {
      _messages.add(
        Message(
          text: text,
          time:
          '${DateTime.now().hour % 12 == 0 ? 12 : DateTime.now().hour % 12}:${DateTime.now().minute.toString().padLeft(2, '0')} ${DateTime.now().hour < 12 ? 'Am' : 'Pm'}',
          isSender: true,
          senderName: _userName,
        ),
      );
    });
    _textController.clear();

    if (_socketChannel != null) {
      final Map<String, dynamic> messageData = {
        'content': text,
        'name_from': _userName,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'is_agent': false,
      };
      _messageService.sendMessageViaWebSocket(messageData, _socketChannel!);
    } else {
      print('WebSocket channel not established. Message not sent.');
    }
  }

  void _handlePostMessage(String text) async {
    if (text.trim().isEmpty) return;

    try {
      await _initiateChatIfNeeded();
    } catch (e) {
      return;
    }

    final tempMessage = Message(
      text: text,
      time: 'Sending...',
      isSender: true,
      senderName: _userName,
    );
    setState(() {
      _messages.add(tempMessage);
    });
    _textController.clear();

    try {
      final responseData = await _messageService.sendMessageViaPost(text);
      final String sentAt = responseData['sent_at'] ??
          '${DateTime.now().hour % 12 == 0 ? 12 : DateTime.now().hour % 12}:${DateTime.now().minute.toString().padLeft(2, '0')} ${DateTime.now().hour < 12 ? 'Am' : 'Pm'}';

      setState(() {
        final messageIndex = _messages.indexOf(tempMessage);
        if (messageIndex != -1) {
          _messages[messageIndex] = Message(
            text: text,
            time: sentAt,
            isSender: true,
            senderName: _userName,
          );
        }
      });

    } catch (e) {
      print('Error sending message via POST: $e');
      _showSnackBar('Failed to send message. Please try again.', isError: true);
      // Optional: remove the temp message if sending failed
      setState(() {
        _messages.remove(tempMessage);
      });
    }
  }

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

    if (index == _currentIndex) {
      return;
    }


    switch (index) {
      case 0:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
        break;
      case 1:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfileSideMenu()),
        );
        break;
      case 2:
      // This is the current screen.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const NotificationScreen()),
        );
        break;
      case 3:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SupportPage()),
        );
        break;
      case 4:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HistoricalDataScreen()),
        );
      default:

    }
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
            _buildDropdownFieldWithIcon(
              'Service_Type'.tr(),
              [
                'car'.tr(),
                'university'.tr(),
                'school'.tr(),
              ],
              _selectedServiceType,
                  (val) {
                setState(() => _selectedServiceType = val);
                _checkFormValidity();
              },
              hintText: 'Select_your_Service_Type'.tr(),
              suffixIconPath: "assets/images/png/Group 7.png",
            ),
            const SizedBox(height: 15),
            _buildTextFieldWithLabel(
              'Subscription_ID_No'.tr(),
              'T2NJOES#',
              controller: _subscriptionIdController,
              suffixIconPath: "assets/images/png/id.png",
            ),
            const SizedBox(height: 15),
            _buildTextFieldWithLabel(
              'Subject'.tr(),
              'Write_your_Subject'.tr(),
              controller: _subjectController,
            ),
            const SizedBox(height: 15),
            _isLoadingCategories
                ? const Center(child: CircularProgressIndicator())
                : _buildDropdownField(
              'Complain_About'.tr(),
              _complaintCategories
                  .map((category) => category['title'] as String)
                  .toList(),
              _selectedComplainAbout,
                  (val) {
                setState(() => _selectedComplainAbout = val);
                _checkFormValidity();
              },
              hintText: 'Select_your_Complaint_About'.tr(),
            ),
            const SizedBox(height: 15),
            _buildTextFieldWithLabel(
              'Description'.tr(),
              'Write_your_Complaint_Description'.tr(),
              controller: _descriptionController,
              maxLines: 5,
            ),
            const SizedBox(height: 15),
            _buildAttachmentsField(),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: (_isSubmitButtonEnabled && !_isLoading)
                    ? _submitComplaint
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: (_isSubmitButtonEnabled && !_isLoading)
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
                child: _isLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    :  Text(
                  'Submit_My_Complaint'.tr(),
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
                  child:  Text(
                    'Today'.tr(),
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
              suffixIcon: suffixIconPath != null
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
                hintText ?? 'Select_an_option'.tr(),
                style: const TextStyle(color: Colors.black54),
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: Colors.black54,
              ),
              onChanged: onChanged,
              items: options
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

  Widget _buildDropdownFieldWithIcon(
      String label,
      List<String> options,
      String? selectedValue,
      ValueChanged<String?> onChanged, {
        String? hintText,
        String? suffixIconPath,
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
                hintText ?? 'Select_an_option'.tr(),
                style: const TextStyle(color: Colors.black54),
              ),
              icon: suffixIconPath != null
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
              items: options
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
         Text(
          'Attachments'.tr(),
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
                        ? 'Complaint_Attachments'.tr()
                        : _selectedFiles.map((f) => f.name).join(', '),
                    style: TextStyle(
                      color: _selectedFiles.isEmpty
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
                        onSubmitted: (text) => _handlePostMessage(text),
                        decoration:  InputDecoration(
                          hintText: 'Type_here'.tr(),
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(color: Colors.black),
                        textAlign: TextAlign.left,
                      ),
                    ),
                    GestureDetector(
                      onTap: _pickFiles,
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
                onTap: () => _handlePostMessage(_textController.text),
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
                     Text(
                      'Complaint_Support'.tr(),
                      style: TextStyle(
                        color: ColorManager.darkGray,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                 Padding(
                  padding: EdgeInsets.only(left: 20.0),
                  child: Text(
                    'Help_Support'.tr(),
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
                        boldLabel: 'Complaint'.tr(),
                        selectedColor: ColorManager.blue,
                      ),
                    )
                  else
                    Expanded(
                      child: _buildTab(
                        isSelected: false,
                        onTap: () => onTabTapped(0),
                        iconPath: 'assets/images/png/file-dislike.png',
                        boldLabel: 'Complaint'.tr(),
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
                        boldLabel: 'Chat'.tr(),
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
                        boldLabel: 'Chat'.tr(),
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

  Widget _buildTab({
    required bool isSelected,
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
            padding:
            const EdgeInsets.only(left: 50.0, top: 8, right: 10.0),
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
                        TextSpan(
                            text: label,
                            style: TextStyle(
                                fontSize: 16,
                                color: isSelected
                                    ? selectedColor
                                    : Colors.black)),
                        TextSpan(
                            text: boldLabel,
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? selectedColor
                                    : Colors.black)),
                      ],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )
              : Padding(
            padding: const EdgeInsets.only(right: 30.0, left: 15),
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
                      TextSpan(
                          text: label,
                          style: TextStyle(
                              fontSize: 14,
                              color: isSelected
                                  ? selectedColor
                                  : Colors.black)),
                      TextSpan(
                          text: boldLabel,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? selectedColor
                                  : Colors.black)),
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