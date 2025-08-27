import 'package:flutter/material.dart';
import '../../resources/color_manager.dart';
import '../API/route-api-service.dart';

class CustomizedRouteTimeConfirmationContent extends StatefulWidget {
  final String pickUpAddress;
  final String dropOffAddress;
  final VoidCallback onChangeDestination;
  // Corrected the type of onNext to accept List<Point>
  final Function(List<Point>) onNext;
  final int? selectedRoute; // New: Selected route from previous screen
  final List<String> selectedDaysPerWeek; // New: Selected days from previous screen

  const CustomizedRouteTimeConfirmationContent({
    super.key,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.onChangeDestination,
    required this.onNext,
    this.selectedRoute, // Make it nullable if a route might not always be pre-selected
    required this.selectedDaysPerWeek, // This should always be provided
  });

  @override
  State<CustomizedRouteTimeConfirmationContent> createState() => _CustomizedRouteTimeConfirmationContentState();
}

class _CustomizedRouteTimeConfirmationContentState extends State<CustomizedRouteTimeConfirmationContent> {
  final double _smallScreenBreakpoint = 600.0;

  int? _selectedRoute; // Initially set from widget.selectedRoute
  // State variables for selected departure and return times for each route and each day
  // Structure: Map<RouteNumber, Map<Day, Time>>
  final Map<int, Map<String, String?>> _selectedDepartureTimes = {};
  String _formattedDays = '';

  // Assuming this variable holds the selected points, which will be passed to onNext
  List<Point> _selectedPoints = [];


  @override
  void initState() {
    super.initState();
    _selectedRoute = widget.selectedRoute;
    _formattedDays = _formatDaysForDisplay(widget.selectedDaysPerWeek);


    if (_selectedRoute != null) {
      _selectedDepartureTimes[_selectedRoute!] = {};

      // Iterate directly over the List<String>
      for (var day in widget.selectedDaysPerWeek) {
        // Pre-select a default time for the selected route and day, if available
        // For example, if Route 2 and Sundays are selected, pre-fill with '9:00 AM'
        if (_selectedRoute == 2 && day == 'Sundays') { // 'day' is now directly the string
          _selectedDepartureTimes[_selectedRoute!]![day] = '9:00 AM';
        } else {
          _selectedDepartureTimes[_selectedRoute!]![day] = null;
        }
      }
    }
  }

  bool _areAllFieldsValid() {
    // Implement your validation logic here. For now, always return true.
    // This will need to be updated to check if all selected times for all selected days are non-null.
    if (_selectedRoute == null) return false;

    for (var day in widget.selectedDaysPerWeek) {
      if (_selectedDepartureTimes[_selectedRoute!]?[day] == null) {
        return false;
      }
    }
    return true;
  }

  // Modified: Change days parameter type to List<String>
  String _formatDaysForDisplay(List<String> days) {
    if (days.isEmpty) {
      return 'No days selected';
    }
    // Formats the list of strings like ['Sunday', 'Monday'] to 'Sunday | Monday'
    return days.join(' | ');
  }

  Widget _buildNextButton(bool isSmallScreen) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: SizedBox(
                width: 160,
                height: 60,
                child: ElevatedButton(
                  onPressed: _areAllFieldsValid()
                      ? () {
                    widget.onNext(_selectedPoints);
                  }
                      : null, // Disable if not valid
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.blue,
                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Next',
                    style: TextStyle(
                        fontSize: isSmallScreen ? 16 : 18,
                        color: Colors.white
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDestinationSection(bool isSmallScreen) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Destination',
                style: TextStyle(
                    fontSize: isSmallScreen ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.darkGray),
              ),
              TextButton(
                onPressed: () {
                  widget.onChangeDestination();
                  debugPrint('Change Destination Tapped!');
                },
                child: Text(
                  'Change',
                  style: TextStyle(color: ColorManager.blue, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildPickUpDropOffAddresses(),
          const SizedBox(height: 20),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Chosen Route | ',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ColorManager.black,
                  ),
                ),
                TextSpan(
                  text: 'Customized',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w300,
                    color: ColorManager.black,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  Widget _buildRouteCard({
    required int routeNumber,
    required String pickUpPoint,
    required List<String> departureTimes,
    required bool isSmallScreen,
    required String formattedDays,
  }) {
    return Center(
      child: Card(
        elevation: 8,
        shadowColor: ColorManager.blue.withOpacity(0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: ColorManager.lightBlue1,
        child: SizedBox(
          width: isSmallScreen ? MediaQuery.of(context).size.width * 0.9 : 572,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Image.asset('assets/images/png/route.png', color: ColorManager.blue, width: 24, height: 24),
                    const SizedBox(width: 8),
                    Text(
                      'Route $routeNumber',
                      style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          color: ColorManager.blue),
                    ),
                    const Spacer(),
                    Icon(Icons.check_circle, color: ColorManager.blue, size: 24),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 25.0),
                  child: GestureDetector(
                    onTap: () {
                      debugPrint('View Route $routeNumber Tapped!');
                    },
                    child: Text(
                      'View Route',
                      style: TextStyle(
                          color: ColorManager.blue,
                          decoration: TextDecoration.underline,
                          fontSize: isSmallScreen ? 13 : 14),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Days: $formattedDays',
                  style: TextStyle(fontSize: isSmallScreen ? 13 : 14, color: ColorManager.darkGray, fontWeight: FontWeight.bold),
                ),
                // CORRECTED: Changed text to "Pick-Up Point"
                Text(
                  'Pick-Up Point: $pickUpPoint',
                  style: TextStyle(fontSize: isSmallScreen ? 13 : 14, color: ColorManager.darkGray, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
                Text(
                  'Customize Times per chosen Days',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isSmallScreen ? 14 : 16,
                      color: ColorManager.darkGray),
                ),
                const SizedBox(height: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var day in widget.selectedDaysPerWeek)
                      _buildDaySection(
                        routeNumber: routeNumber,
                        day: day,
                        departureTimes: departureTimes,
                        isSmallScreen: isSmallScreen,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDaySection({
    required int routeNumber,
    required String day,
    required List<String> departureTimes,
    required bool isSmallScreen,
  }) {
    if (!_selectedDepartureTimes.containsKey(routeNumber)) {
      _selectedDepartureTimes[routeNumber] = {};
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          day,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isSmallScreen ? 14 : 16,
              color: ColorManager.darkGray),
        ),
        const SizedBox(height: 8),
        Text(
          'Departure',
          style: TextStyle(
              fontSize: isSmallScreen ? 13 : 14,
              color: ColorManager.darkGray),
        ),
        const SizedBox(height: 8),
        _buildTimeButtons(
          times: departureTimes,
          isSmallScreen: isSmallScreen,
          selectedTime: _selectedDepartureTimes[routeNumber]?[day],
          onTimeSelected: (time) {
            setState(() {
              _selectedDepartureTimes[routeNumber]![day] = time;
              _areAllFieldsValid(); // Re-evaluate validity
            });
          },
          isEnabled: true,
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  Widget _buildTimeButtons({
    required List<String> times,
    required bool isSmallScreen,
    required String? selectedTime,
    required ValueChanged<String> onTimeSelected,
    required bool isEnabled,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: times.map((time) {
          final isSelected = time == selectedTime;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: SizedBox(
              height: 38,
              child: OutlinedButton(
                onPressed: isEnabled ? () => onTimeSelected(time) : null,
                style: OutlinedButton.styleFrom(
                  backgroundColor: isSelected ? ColorManager.blue : Colors.transparent, //
                  side: BorderSide(
                    color: ColorManager.blue,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  time,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 14 : 16,
                    color: isSelected ? Colors.white : ColorManager.blue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;

    return SingleChildScrollView(
      child: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDestinationSection(isSmallScreen),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            if (_selectedRoute != null)
              _buildRouteCard(
                routeNumber: _selectedRoute!,
                pickUpPoint: widget.pickUpAddress,
                departureTimes: ['8:00 AM', '9:00 AM', '10:00 AM', '11:00 AM', '12:00 PM', '1:00 PM'],
                isSmallScreen: isSmallScreen,
                formattedDays: _formattedDays,
              ),
            _buildNextButton(isSmallScreen),
            SizedBox(height: isSmallScreen ? 15 : 20),
          ],
        ),
      ),
    );
  }

  // CORRECTED: Added fontWeight to match the characteristics of the docx file.
  Widget _buildPickUpDropOffAddresses() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              const SizedBox(height: 5),
              Icon(Icons.circle_outlined, color: ColorManager.blue, size: 10),
              SizedBox(
                height: 50,
                child: CustomPaint(painter: DashedLinePainter()),
              ),
              Icon(Icons.circle, color: ColorManager.blue, size: 10),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pick-Up:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.pickUpAddress,
                  style: TextStyle(fontSize: 13, color: ColorManager.black, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                Text(
                  'Drop-off:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: ColorManager.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.dropOffAddress,
                  style: TextStyle(fontSize: 13, color: ColorManager.black, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5, dashSpace = 3, startY = 0;
    final paint = Paint()
      ..color = ColorManager.blue
      ..strokeWidth = 1;
    while (startY < size.height) {
      canvas.drawLine(Offset(0, startY), Offset(0, startY + dashWidth), paint);
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}