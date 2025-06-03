import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../Navigation_Bottom/navigation_bottom.dart';
import 'complain_details.dart';
import 'header.dart';

class ComplaintSupportScreen extends StatefulWidget {
  @override
  _ComplaintSupportScreenState createState() => _ComplaintSupportScreenState();
}

class _ComplaintSupportScreenState extends State<ComplaintSupportScreen> {
  final TextEditingController _serviceTypeController = TextEditingController();
  final TextEditingController _subscriptionIdController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  String? _selectedComplainAbout;
  final TextEditingController _descriptionController = TextEditingController();
  List<PlatformFile> _selectedFiles = [];
  bool _isSubmitButtonEnabled = false;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _serviceTypeController.addListener(_checkFormValidity);
    _subscriptionIdController.addListener(_checkFormValidity);
    _subjectController.addListener(_checkFormValidity);
    _descriptionController.addListener(_checkFormValidity);
  }

  @override
  void dispose() {
    _serviceTypeController.dispose();
    _subscriptionIdController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _checkFormValidity() {
    setState(() {
      _isSubmitButtonEnabled = _serviceTypeController.text.isNotEmpty &&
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
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            CommonHeader(
              title: 'Complaint & Support',
              subtitle: 'Help & Support.',
              selectedTab: 'complaint', // Indicate that this is the complaint tab
            ),

            // Main Content (Scrollable)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTextFieldWithLabel(
                      'Service Type',
                      'Private Car Service',
                      controller: _serviceTypeController,
                      suffixIcon: Icons.unfold_more,
                    ),
                    SizedBox(height: 15),
                    _buildTextFieldWithLabel(
                      'Subscription ID No.',
                      'T2NJOES#',
                      controller: _subscriptionIdController,
                      suffixIcon: Icons.copy,
                    ),
                    SizedBox(height: 15),
                    _buildTextFieldWithLabel(
                      'Subject',
                      'Write your Subject',
                      controller: _subjectController,
                    ),
                    SizedBox(height: 15),
                    _buildDropdownField(
                      'Complain About',
                      [
                        'Billing Issue',
                        'Service Interruption',
                        'Technical Support',
                        'Other'
                      ],
                      _selectedComplainAbout,
                          (String? newValue) {
                        setState(() {
                          _selectedComplainAbout = newValue;
                        });
                        _checkFormValidity();
                      },
                      hintText: 'Select your Complaint About',
                    ),
                    SizedBox(height: 15),
                    _buildTextFieldWithLabel(
                      'Description',
                      'Write your Complaint Description',
                      controller: _descriptionController,
                      maxLines: 5,
                    ),
                    SizedBox(height: 15),
                    _buildAttachmentsField(),
                    SizedBox(height: 30),
                    Center(
                      child: ElevatedButton(
                        onPressed: _isSubmitButtonEnabled
                            ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ComplaintConfirmationScreen(
                                complaintDetails: {
                                  'serviceType': _serviceTypeController.text,
                                  'subscriptionId': _subscriptionIdController.text,
                                  'subject': _subjectController.text,
                                  'complainAbout': _selectedComplainAbout!,
                                  'description': _descriptionController.text,
                                  'attachments': _selectedFiles,
                                },
                              ),
                            ),
                          );
                        }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isSubmitButtonEnabled
                              ? Color(0xFF1976D2)
                              : Colors.grey,
                          padding: EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Submit My Complaint',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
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

  Widget _buildTextFieldWithLabel(
      String label,
      String hintText, {
        TextEditingController? controller,
        IconData? suffixIcon,
        int maxLines = 1,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              hintText: hintText,
              hintStyle: TextStyle(color: Colors.black54),
              border: InputBorder.none,
              suffixIcon: suffixIcon != null
                  ? Icon(suffixIcon, color: Colors.black54)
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
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedValue,
              hint: Text(
                hintText ?? 'Select an option',
                style: TextStyle(color: Colors.black54),
              ),
              icon: Icon(Icons.keyboard_arrow_down, color: Colors.black54),
              onChanged: onChanged,
              items: options.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value, style: TextStyle(color: Colors.black87)),
                );
              }).toList(),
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
          'Attachments',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: _pickFiles,
          child: Container(
            decoration: BoxDecoration(
              color: Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _selectedFiles.isEmpty
                          ? 'Complaint Attachments'
                          : _selectedFiles.map((file) => file.name).join(', '),
                      style: TextStyle(
                        color: _selectedFiles.isEmpty ? Colors.black54 : Colors.black,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  Icon(Icons.cloud_upload_outlined, color: Colors.black54),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Upload images or Files relevant to your complaint.',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
        if (_selectedFiles.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _selectedFiles.asMap().entries.map((entry) {
                int index = entry.key;
                PlatformFile file = entry.value;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0),
                  child: Row(
                    children: [
                      Icon(Icons.insert_drive_file, size: 16, color: Colors.grey.shade700),
                      SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          file.name,
                          style: TextStyle(fontSize: 12, color: Colors.black87),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, size: 16, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _selectedFiles.removeAt(index);
                          });
                          _checkFormValidity();
                        },
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}