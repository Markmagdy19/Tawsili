import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:tawsilii/presentation/complaint/test.dart';
import '../base/Navigation_Bottom/navigation_bottom.dart';
import 'api_service.dart';
import 'complaint_details/complain_details.dart';
import '../chat/complaint_chat_screen.dart';
import '../resources/color_manager.dart';

class ComplaintSupportScreen extends StatefulWidget {
  @override
  _ComplaintSupportScreenState createState() => _ComplaintSupportScreenState();
}

class _ComplaintSupportScreenState extends State<ComplaintSupportScreen>
    with SingleTickerProviderStateMixin {
  // Text editing controllers for the form fields
  final TextEditingController _serviceTypeController = TextEditingController();
  final TextEditingController _subscriptionIdController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  String? _selectedComplainAbout; // Stores the selected complaint category
  final TextEditingController _descriptionController = TextEditingController();
  List<PlatformFile> _selectedFiles = []; // List of selected files for attachments
  bool _isSubmitButtonEnabled = false; // Controls the submit button's enabled state
  bool _isLoading = false; // Indicates if an API call is in progress

  int _currentIndex = 0;
  int _selectedIndex = 0;

  // Initialize ApiService instance
  final ApiServicee _apiService = ApiServicee();

  @override
  void initState() {
    super.initState();
    // Add listeners to text controllers to enable/disable the submit button dynamically
    _serviceTypeController.addListener(_checkFormValidity);
    _subscriptionIdController.addListener(_checkFormValidity);
    _subjectController.addListener(_checkFormValidity);
    _descriptionController.addListener(_checkFormValidity);
  }

  @override
  void dispose() {
    // Dispose all text controllers to prevent memory leaks when the widget is removed
    _serviceTypeController.dispose();
    _subscriptionIdController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Checks if all required fields are filled to enable the submit button
  void _checkFormValidity() {
    setState(() {
      _isSubmitButtonEnabled = _serviceTypeController.text.isNotEmpty &&
          _subscriptionIdController.text.isNotEmpty &&
          _subjectController.text.isNotEmpty &&
          _selectedComplainAbout != null &&
          _descriptionController.text.isNotEmpty;
    });
  }

  // Allows the user to pick files from their device
  Future<void> _pickFiles() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: true, // Allow selecting multiple files
        type: FileType.custom, // Specify custom file types
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'doc', 'docx'], // Allowed extensions
      );

      if (result != null) {
        setState(() {
          _selectedFiles = result.files; // Update the list of selected files
        });
      }
      _checkFormValidity(); // Re-check form validity after picking files
    } catch (e) {
      // Print any error that occurs during file picking
      print('Error picking files: $e');
      _showSnackBar('Error picking files: $e', isError: true);
    }
  }

  // Handles submission of the complaint form
  Future<void> _submitComplaint() async {
    // Prevent multiple submissions and ensure button is enabled
    if (!_isSubmitButtonEnabled || _isLoading) return;

    setState(() {
      _isLoading = true; // Set loading state to true
    });

    try {
      // Prepare the complaint data to be sent to the API
      final Map<String, dynamic> complaintData = {
        'serviceType': _serviceTypeController.text,
        'subscriptionId': _subscriptionIdController.text,
        'subject': _subjectController.text,
        'complainAbout': _selectedComplainAbout!,
        'description': _descriptionController.text,
      };

      // Call the API service to submit the complaint
      final response = await _apiService.submitComplaint(
        complaintData: complaintData,
        attachments: _selectedFiles,
      );

      // Check the response status for success
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Log the success message including status and data
        print('Complaint submitted successfully!');
        print('Response Status: ${response.statusCode}');
        print('Response Data: ${response.data}');

        // Navigate to confirmation screen on successful submission
        if (mounted) { // Check if the widget is still in the widget tree
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ComplaintConfirmationScreen(
                complaintDetails: complaintData, // Pass the submitted data
              ),
            ),
          );
        }
        _showSnackBar('Complaint submitted successfully!');
      } else {
        // Handle non-200/201 responses
        print('API returned status code: ${response.statusCode}');
        print('Response Data: ${response.data}'); // Print the response data for non-success cases
        _showSnackBar('Failed to submit complaint. Status: ${response.statusCode}', isError: true);
      }
    } on DioException catch (e) {
      // Handle Dio-specific errors (network issues, server errors)
      String errorMessage = 'Error submitting complaint: ';
      if (e.response != null) {
        // Error from server response
        errorMessage += 'Server responded with status ${e.response!.statusCode}.';
        if (e.response!.data != null) {
          errorMessage += ' Data: ${e.response!.data}';
          print('DioException Response Status: ${e.response!.statusCode}'); // Print status for DioException
          print('DioException Response Data: ${e.response!.data}'); // Print data for DioException
        }
      } else {
        // Network error or request setup error
        errorMessage += 'No response from server. Check your internet connection or API URL.';
      }
      print(errorMessage);
      _showSnackBar(errorMessage, isError: true);
    } catch (e) {
      // Catch any other unexpected errors
      print('An unexpected error occurred during complaint submission: $e');
      _showSnackBar('An unexpected error occurred: $e', isError: true);
    } finally {
      setState(() {
        _isLoading = false; // Reset loading state
      });
    }
  }

  // Helper function to show a SnackBar message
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

    setState(() => _selectedIndex = index); // Update the selected tab index

    if (index == 1) {
      // Navigate to ChatScreen when Chat tab is selected
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ComplainChatScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    const double headerHeight = 200.0;
    const double tabBarHeight = 63.0;
    const double outerBorderRadius = 70.5;
    const double selectedTabWidth = 311.0; // Desired fixed width for the selected tab

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: headerHeight,
              child: Stack(
                children: [
                  // Custom painter for the header's background curve
                  CustomPaint(
                    size: Size(screenWidth, headerHeight),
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
                              icon: const Icon(Icons.arrow_back, color: Colors.black),
                              onPressed: () => Navigator.pop(context),
                            ),
                            const SizedBox(width: 8),
                            // Screen title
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
                        // Screen subtitle
                        const Padding(
                          padding: EdgeInsets.only(left: 20.0),
                          child: Text(
                            'Help & Support.',
                            style: TextStyle(color: Colors.black54, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Positioned widget for the tab bar at the bottom of the header
                  Positioned(
                    left: -25, // Adjusted to align correctly with the design
                    right: 0,
                    bottom: -13, // Adjusted to align correctly with the design
                    child: Container(
                      height: tabBarHeight,
                      width: screenWidth,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(outerBorderRadius)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start, // Align tabs to the start
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Complaint tab
                          if (_selectedIndex == 0) // If Complaint tab is selected
                            SizedBox(
                              width: selectedTabWidth, // Fixed width when selected
                              child: _buildTab(
                                isSelected: true,
                                onTap: () => _onTabTapped(0),
                                iconPath: 'assets/images/png/file-dislike.png',
                                label: 'Submit a ',
                                boldLabel: 'Complaint',
                              ),
                            )
                          else // If Complaint tab is not selected
                            Expanded( // Expands to fill remaining space
                              child: _buildTab(
                                isSelected: false,
                                onTap: () => _onTabTapped(0),
                                iconPath: 'assets/images/png/file-dislike.png',
                                label: 'Submit a ',
                                boldLabel: 'Complaint',
                              ),
                            ),
                          // Chat tab
                          if (_selectedIndex == 1)
                            SizedBox(
                              width: selectedTabWidth, // Fixed width when selected
                              child: _buildTab(
                                isSelected: true,
                                onTap: () => _onTabTapped(1),
                                iconPath: 'assets/images/png/headset.png',
                                label: '',
                                boldLabel: 'Chat',
                              ),
                            )
                          else // If Chat tab is not selected
                            Expanded( // Expands to fill remaining space
                              child: _buildTab(
                                isSelected: false,
                                onTap: () => _onTabTapped(1),
                                iconPath: 'assets/images/png/headset.png',
                                label: '',
                                boldLabel: 'Chat',
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipPath( // Apply the new clipper to the main body content
                clipper: TCustomCurvedEdges(),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 23.0, vertical: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Service Type text field
                      _buildTextFieldWithLabel('Service Type', 'Private Car Service', controller: _serviceTypeController, suffixIconPath: "assets/images/png/Group 7.png"),
                      const SizedBox(height: 15),
                      // Subscription ID text field
                      _buildTextFieldWithLabel('Subscription ID No.', 'T2NJOES#', controller: _subscriptionIdController, suffixIconPath: "assets/images/png/id.png"),
                      const SizedBox(height: 15),
                      // Subject text field
                      _buildTextFieldWithLabel('Subject', 'Write your Subject', controller: _subjectController),
                      const SizedBox(height: 15),
                      // Complain About dropdown
                      _buildDropdownField('Complain About', ['Billing Issue', 'Service Interruption', 'Technical Support', 'Other'], _selectedComplainAbout, (val) {
                        setState(() => _selectedComplainAbout = val);
                        _checkFormValidity();
                      }, hintText: 'Select your Complaint About'),
                      const SizedBox(height: 15),
                      _buildTextFieldWithLabel('Description', 'Write your Complaint Description', controller: _descriptionController, maxLines: 5),
                      const SizedBox(height: 15),
                      _buildAttachmentsField(),
                      const SizedBox(height: 30),
                      Center(
                        child: ElevatedButton(
                          // Call _submitComplaint when the button is pressed
                          onPressed: (_isSubmitButtonEnabled && !_isLoading) ? _submitComplaint : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: (_isSubmitButtonEnabled && !_isLoading) ? const Color(0xFF1976D2) : Colors.grey, // Dynamic background color
                            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 15),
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
                          ) // Show loading indicator
                              : const Text(
                            'Submit My Complaint',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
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

  Widget _buildTab({required bool isSelected, required VoidCallback onTap, required String iconPath, required String label, required String boldLabel}) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: isSelected ? TCustomIndicatorPainter() : TSelectedCategoryPainter(isSelected: isSelected),
        child: Container(
          height:63 ,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(iconPath, color: isSelected ? ColorManager.blue : Colors.black, width: 40, height: 40),
              const SizedBox(width: 4),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: label, style: TextStyle(fontSize: 16, color: isSelected ? ColorManager.blue : Colors.black)),
                    TextSpan(text: boldLabel, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isSelected ? ColorManager.blue : Colors.black)),
                  ],
                ),
              ),
            ],
          ),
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
              fontSize: 14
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
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                  color: Colors.black54,
                ),
              )
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  // Reusable widget for dropdown fields with a label
  Widget _buildDropdownField(String label, List<String> options, String? selectedValue, ValueChanged<String?> onChanged, {String? hintText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedValue,
              hint: Text(hintText ?? 'Select an option', style: const TextStyle(color: Colors.black54)),
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.black54),
              onChanged: onChanged,
              items: options.map((val) => DropdownMenuItem(value: val, child: Text(val, style: const TextStyle(color: Colors.black87)))).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // Widget for the attachments section
  Widget _buildAttachmentsField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Attachments', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickFiles, // Call _pickFiles when tapped
          child: Container(
            decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade300)),
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _selectedFiles.isEmpty ? 'Complaint Attachments' : _selectedFiles.map((f) => f.name).join(', '),
                    style: TextStyle(color: _selectedFiles.isEmpty ? Colors.black54 : Colors.black),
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
}

// CustomPainter for the gradient header background
class HeaderCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFEEF6FF), Color(0xFF1877F2)], // Gradient colors
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// CustomClipper for the top of the body content, creating the triple curve as in clip.png.
class TCustomCurvedEdges extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    // Start from the top-left corner
    path.lineTo(0, size.height); // Draw a straight line down to the bottom-left corner

    // First quadratic Bezier curve (bottom-left to a point further right and slightly up)
    final firstCurve = Offset(0, size.height-20);
    final lastCurve = Offset(30, size.height-20);
    path.quadraticBezierTo(firstCurve.dx, firstCurve.dy, lastCurve.dx, lastCurve.dy);


    final firstCurveControl = Offset(0, size.height - 20); // Controls the dip
    final secondLastCurve = Offset(30, size.height - 20); // End of the first curve segment
    path.quadraticBezierTo(firstCurveControl.dx, firstCurveControl.dy, secondLastCurve.dx, secondLastCurve.dy);

    // Second quadratic Bezier curve (continues the curve across the bottom)
    final secondCurveControl = Offset(size.width / 2, size.height - 50); // Deeper dip in the middle
    final secondCurveEnd = Offset(size.width - 30, size.height - 20); // End of the second curve segment
    path.quadraticBezierTo(secondCurveControl.dx, secondCurveControl.dy, secondCurveEnd.dx, secondCurveEnd.dy);


    // Third quadratic Bezier curve (from right side of middle curve to bottom-right corner)
    final thirdCurveControl = Offset(size.width, size.height - 20); // Controls the dip on the right
    final thirdCurveEnd = Offset(size.width, size.height); // End point, straight to bottom-right
    path.quadraticBezierTo(thirdCurveControl.dx, thirdCurveControl.dy, thirdCurveEnd.dx, thirdCurveEnd.dy);

    path.lineTo(size.width, 0); // Straight line up to the top-right corner
    path.close(); // Close the path, drawing a straight line back to the starting point (0,0) implicitly.

    return path;
  }

  @override
  // Setting shouldReclip to true to ensure the curve adapts if the size changes.
  bool shouldReclip(CustomClipper<Path> oldClipper) => true;
}


// Updated CurvedTabClipper to match the curve.png image (concave left side for tabs)
class CurvedTabClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    // These values are adjusted to visually match the curve in 'curve.png'
    // 'concaveDepth' controls how far from the left edge the curve begins and ends vertically.
    // 'deepestPointX' controls how far inwards the curve's deepest point goes.
    double concaveDepth = 30.0; // Adjusted for a slightly less aggressive start/end
    double deepestPointX = -15.0; // Adjusted for a less extreme inward curve

    Path path = Path();

    // 1. Start at the Top-Right Corner of the tab's bounding box
    path.moveTo(size.width, 0);

    // 2. Draw a straight line down to the Bottom-Right Corner
    path.lineTo(size.width, size.height);

    // 3. Draw a straight line from the Bottom-Right to the bottom start of the left curve
    // This point is at (concaveDepth, size.height), defining the vertical line segment before the curve starts.
    path.lineTo(concaveDepth, size.height);

    // 4. Define the concave curve for the left side using a quadratic Bezier curve.
    // The curve starts at (concaveDepth, size.height) (from the previous lineTo).
    // The control point (deepestPointX, size.height / 2) pulls the curve inwards
    // and up/down towards the middle of the tab's height.
    // The curve ends at (concaveDepth, 0).
    path.quadraticBezierTo(
      deepestPointX,       // x-coordinate of the control point (pulls the curve inward)
      size.height / 2,     // y-coordinate of the control point (vertical center for the dip)
      concaveDepth,        // x-coordinate of the end point of the curve
      0,                   // y-coordinate of the end point of the curve (top edge)
    );

    // 5. Close the path. This draws a straight line from the current point
    // (concaveDepth, 0) back to the starting point of the path (size.width, 0),
    // effectively completing the top straight edge.
    path.close();

    return path;
  }

  @override
  // Setting shouldReclip to false indicates that the clipper does not need
  // to reclip if its properties haven't changed, optimizing performance.
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
