import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/complaint/curves&edges.dart';
import 'package:tawsilii/presentation/privateCar/Subscription_private_car_package/cancelled_subscription/cancelled_subscription_details.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import '../chat/chat_Response/chat_Screen_History.dart';
import 'api_service.dart';
import 'complaint_details/complain_details.dart';

class ComplaintFormSupportScreenHistory extends StatefulWidget {
  const ComplaintFormSupportScreenHistory({super.key});

  @override
  State<ComplaintFormSupportScreenHistory> createState() => _ComplaintFormSupportScreenHistoryState();
}

class _ComplaintFormSupportScreenHistoryState extends State<ComplaintFormSupportScreenHistory> {
  int _selectedIndex = 0; // Default to 'Complaint Forms' tab
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_selectedIndex == index) {
      return; // Do nothing if the same tab is tapped
    }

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
      backgroundColor:ColorManager.BlueNotification,

      body: Column(
        children: [
          HeaderSection(
            selectedIndex: _selectedIndex,
            onTabTapped: _onTabTapped,
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.all(20),
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                children: [
                  // Page for Complaint Forms
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 30),
                        // Example usage with a hardcoded ID for demonstration
                        // In a real app, these IDs would come from a list fetched from an API
                        SubscriptionTile(
                          title: "Private Car Plan # 1",
                          id: "1", // Use "1" as the ID to fetch the example data
                          isCancelled: false,
                          selectedIndex: _selectedIndex,
                        ),
                        SubscriptionTile(
                          title: "Private Car Plan # 2",
                          id: "2", // Another example ID
                          isCancelled: false,
                          selectedIndex: _selectedIndex,
                        ),
                      ],
                    ),
                  ),
                  // Page for Chat History
                  SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 30),
                        ...List.generate(7, (index) =>
                            SubscriptionTile(
                              title: "Private Car Plan # ${index + 1}",
                              id: "${index + 3}", // Example IDs for chat history
                              isCancelled: true,
                              selectedIndex: _selectedIndex,
                            )
                        ),
                      ],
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
}

class HeaderSection extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabTapped;

  const HeaderSection({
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
                      'Support History',
                      style: TextStyle(
                        color: ColorManager.darkGray,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          Positioned(
            left:20,
            right: 17,
            bottom: 0,
            child: SizedBox(
              height: 50, // Adjusted height to match complaint.dart
              child: Row(
                mainAxisAlignment: selectedIndex == 1
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (selectedIndex == 0)
                    SizedBox(
                      width: MediaQuery.of(context).size.width  * 0.5,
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
                        iconPath: 'assets/images/png/brand-hipchat.png',
                        label: ' ',
                        boldLabel: 'Chat',
                        selectedColor: ColorManager.blue,
                      ),
                    )
                  else
                    Expanded(
                      child: _buildTab(
                        isSelected: false,
                        onTap: () => onTabTapped(1),
                        iconPath: 'assets/images/png/brand-hipchat.png',
                        label: ' ',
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
            padding: const EdgeInsets.only(left: 40.0,top: 8,right: 10.0),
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

class SubscriptionTile extends StatefulWidget {
  final String title;
  final String id;
  final bool isCancelled;
  final int selectedIndex;

  const SubscriptionTile({
    super.key,
    required this.title,
    required this.id,
    this.isCancelled = false,
    required this.selectedIndex,
  });

  @override
  State<SubscriptionTile> createState() => _SubscriptionTileState();
}

class _SubscriptionTileState extends State<SubscriptionTile> {
  bool _isTapped = false;
  late Future<List<Complaint>> _complaintFuture; // Change to List<Complaint>
  final ApiServicee _apiService = ApiServicee(); // Initialize ApiServicee

  @override
  void initState() {
    super.initState();
    _complaintFuture = _fetchComplaintData();
  }

  // Method to fetch complaint data
  Future<List<Complaint>> _fetchComplaintData() async { // Change return type
    try {
      final response = await _apiService.fetchSupportHistoryByType(widget.selectedIndex == 0 ? 'complaint' : 'chat');
      return response; // response is already List<Complaint>
    } catch (e) {
      print('Failed to load complaint data for type ${widget.selectedIndex == 0 ? 'complaint' : 'chat'}: $e');
      // Return an empty list or handle the error appropriately
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    if (_isTapped) {
      backgroundColor = ColorManager.lightBlueBackground;
      textColor = Colors.black;
    } else if (widget.isCancelled) {
      backgroundColor =ColorManager.lightBlueBackground;
      textColor = Colors.black;
    } else {
      backgroundColor =  ColorManager.lightBlueBackground;
      textColor = Colors.black;
    }

    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _isTapped = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isTapped = false;
        });

        // Conditional navigation based on selectedIndex
        if (widget.selectedIndex == 1) { // If 'Chat' tab is selected
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ChatScreen(), // Navigate to ChatScreen
            ),
          );
        } else { // Otherwise, navigate to CancelledSubscriptionDetailsScreen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>  CancelledSubscriptionDetailsScreen(subscriptionId: widget.id,),
            ),
          );
        }
      },
      onTapCancel: () {
        setState(() {
          _isTapped = false;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: FutureBuilder<List<Complaint>>( // Change to List<Complaint>
          future: _complaintFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListTile(
                title: Text(
                  widget.title,
                  style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
                ),
                subtitle: const Text("Loading complaint data..."),
                trailing: const CircularProgressIndicator(),
                isThreeLine: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              );
            } else if (snapshot.hasError) {
              return ListTile(
                title: Text(
                  widget.title,
                  style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
                ),
                subtitle: Text("Error: ${snapshot.error}"),
                trailing: const Icon(Icons.error, color: Colors.red),
                isThreeLine: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              );
            } else if (snapshot.hasData && snapshot.data!.isNotEmpty) { // Add check for empty list
              final List<Complaint> complaints = snapshot.data!; // Get the list of complaints

              // Find the specific complaint by ID from the list
              final Complaint? specificComplaint = complaints.firstWhere(
                    (comp) => comp.id.toString() == widget.id,
                orElse: () => Complaint(id: int.parse(widget.id), data: 'Complaint not found', lastUpdated: 'N/A'),
              );

              // If specificComplaint is still null (shouldn't happen with orElse), handle it
              if (specificComplaint == null || specificComplaint.data == 'Complaint not found') { // Also check the 'data' field
                return const SizedBox.shrink(); // Don't display anything if data not found
              }

              return ListTile(
                title: Text(
                  widget.title,
                  style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Subscription ID Number"),
                        Text(
                          widget.id,
                          style: TextStyle(color: ColorManager.darkGray, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Complaint: ${specificComplaint.data}', // Display the fetched data
                      style: TextStyle(color: textColor, fontSize: 12),
                    ),
                    Text(
                      'Last Updated: ${specificComplaint.lastUpdated}', // Display last updated time
                      style: TextStyle(color: textColor, fontSize: 10),
                    ),
                  ],
                ),
                trailing: Icon(Icons.chevron_right, color: ColorManager.darkGray),
                isThreeLine: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              );
            } else {
              // If snapshot.hasData is true but the list is empty, or there's no data
              return const SizedBox.shrink(); // Don't display anything
            }
          },
        ),
      ),
    );
  }
}