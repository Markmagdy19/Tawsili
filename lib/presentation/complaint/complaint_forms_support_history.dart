import 'package:flutter/material.dart';
import 'package:tawsilii/presentation/complaint/curves&edges.dart';
import 'package:tawsilii/presentation/resources/color_manager.dart';
import '../chat/chat_Response/chat_Screen_History.dart';
import 'api_service.dart';
// import 'complaint_details/complain_details.dart';
import 'complaint_details/complain_details.dart';
import 'complaint_details/complain_details_test.dart';

class ComplaintFormSupportScreenHistory extends StatefulWidget {
  const ComplaintFormSupportScreenHistory({super.key});

  @override
  State<ComplaintFormSupportScreenHistory> createState() => _ComplaintFormSupportScreenHistoryState();
}

class _ComplaintFormSupportScreenHistoryState extends State<ComplaintFormSupportScreenHistory> {
  int _selectedIndex = 0; // Default to 'Complaint Forms' tab
  late PageController _pageController;
  late Future<List<Complaint>> _complaintHistoryFuture; // To hold the API future
  final ApiServicee _apiService = ApiServicee(); // Initialize ApiServicee

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
    _fetchHistory();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _fetchHistory() {
    setState(() {
      _complaintHistoryFuture = _apiService.fetchSupportHistoryByType(
        _selectedIndex == 0 ? 'complaint' : 'chat',
      );
    });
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
    _fetchHistory(); // Fetch new data when the tab changes
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorManager.BlueNotification,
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
                  _fetchHistory(); // Fetch new data when swiping pages
                },
                children: [
                  // Page for Complaint Forms
                  _buildHistoryList(),

                  // Page for Chat History
                  _buildHistoryList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    return FutureBuilder<List<Complaint>>(
      future: _complaintHistoryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                ...snapshot.data!.map((complaint) => SubscriptionTile(
                  complaint: complaint,
                  isChatHistory: _selectedIndex == 1,
                )).toList(),
              ],
            ),
          );
        } else {
          return const Center(child: Text("No history found."));
        }
      },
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
            left: 20,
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
            padding: const EdgeInsets.only(left: 40.0, top: 8, right: 10.0),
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
                        TextSpan(text: label,
                            style: TextStyle(fontSize: 16,
                                color: isSelected ? selectedColor : Colors
                                    .black)),
                        TextSpan(text: boldLabel,
                            style: TextStyle(fontSize: 16,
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
  final Complaint complaint; // Now accepts a Complaint object
  final bool isChatHistory; // To distinguish between complaint and chat history

  const SubscriptionTile({
    super.key,
    required this.complaint,
    required this.isChatHistory,
  });

  @override
  State<SubscriptionTile> createState() => _SubscriptionTileState();
}

class _SubscriptionTileState extends State<SubscriptionTile> {
  bool _isTapped = false;

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = _isTapped ? ColorManager.lightBlueBackground : ColorManager.lightBlueBackground;
    Color textColor = Colors.black;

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

        // MODIFICATION START: Pass the complaint ID to the ChatScreen
        if (widget.isChatHistory) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(chatId: widget.complaint.id.toString()),
            ),
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ComplaintDetailsScreen(
                complaintId: widget.complaint.id.toString(),
              ),
            ),
          );
        }
        // MODIFICATION END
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
        child: ListTile(
          title: Text(
            widget.isChatHistory ? "Chat ID: ${widget.complaint.id}" : "Complaint ID: ${widget.complaint.id}",
            style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                'Details: ${widget.complaint.data}',
                style: TextStyle(color: textColor, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                'Last Updated: ${widget.complaint.lastUpdated}',
                style: TextStyle(color: textColor, fontSize: 10),
              ),
            ],
          ),
          trailing: Icon(Icons.chevron_right, color: ColorManager.darkGray),
          isThreeLine: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        ),
      ),
    );
  }
}
