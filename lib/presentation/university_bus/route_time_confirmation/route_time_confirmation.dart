// route_time_confirmation.dart
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../resources/color_manager.dart';
import '../../live_tracking/map.dart';
import '../API/route-api-service.dart';

class RouteTimeConfirmationContent extends StatefulWidget {
  // Corrected the type of onNext to accept List<Point>
  final Function(List<Point>) onNext;
  final String pickUpAddress;
  final String dropOffAddress;
  final VoidCallback onChangeDestination;
  final Function(int? selectedRoute, String pickUpAddress, List<String> selectedDays) onCustomize;
  final List<String> selectedDaysPerWeek;
  final double pickUpLat;
  final double pickUpLng;
  final double dropOffLat;
  final double dropOffLng;

  const RouteTimeConfirmationContent({
    super.key,
    required this.onNext,
    required this.pickUpAddress,
    required this.dropOffAddress,
    required this.onChangeDestination,
    required this.onCustomize,
    required this.selectedDaysPerWeek,
    required this.pickUpLat,
    required this.pickUpLng,
    required this.dropOffLat,
    required this.dropOffLng,
  });

  @override
  State<RouteTimeConfirmationContent> createState() => _RouteTimeConfirmationContentState();
}

class _RouteTimeConfirmationContentState extends State<RouteTimeConfirmationContent> {
  final double _smallScreenBreakpoint = 600.0;
  bool _isAvaliableDepartureExpanded = false;
  bool _isAvaliableReturnExpanded = false;
  int? _selectedDepartureRoute;
  int? _selectedReturnRoute;
  final Map<int, String?> _selectedDepartureTimes = {};
  final Map<int, String?> _selectedReturnTimes = {};

  bool _isLoading = true;
  String? _errorMessage;
  List<Routes> _departureRoutes = [];
  List<Routes> _returnRoutes = [];

  // Assuming this variable holds the selected points, which will be passed to onNext
  List<Point> _selectedPoints = [];

  final RouteApiService _routeApiService = RouteApiService();

  @override
  void initState() {
    super.initState();
    _fetchRoutes();
  }

  Future<void> _fetchRoutes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final daysForApi = widget.selectedDaysPerWeek.map((day) {
        switch (day.toLowerCase()) {
          case 'mon':
            return 'monday';
          case 'tue':
            return 'tuesday';
          case 'wed':
            return 'wednesday';
          case 'thu':
            return 'thursday';
          case 'fri':
            return 'friday';
          case 'sat':
            return 'saturday';
          case 'sun':
            return 'sunday';
          default:
            return day;
        }
      }).toList();

      final response = await _routeApiService.fetchUniversityRoutes(
        pickUpLat: widget.pickUpLat,
        pickUpLng: widget.pickUpLng,
        dropOffLat: widget.dropOffLat,
        dropOffLng: widget.dropOffLng,
        days: daysForApi, // Use the corrected list of full day names
      );
      setState(() {
        _departureRoutes = response.departureRoutes;
        _returnRoutes = response.returnRoutes;
        _isLoading = false;
        // Assuming you populate _selectedPoints from the fetched routes.
        // For example, if you want to use the first route as a default:
        if (_departureRoutes.isNotEmpty) {
          _selectedPoints = _departureRoutes.first.points;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  bool _areAllFieldsValid() {
    if (_selectedDepartureRoute == null || _selectedReturnRoute == null) {
      return false;
    }
    if (_selectedDepartureTimes[_selectedDepartureRoute!] == null) {
      return false;
    }
    if (_selectedReturnTimes[_selectedReturnRoute!] == null) {
      return false;
    }
    return true;
  }

  String _formatDaysForDisplay(List<String> days) {
    if (days.isEmpty) {
      return 'No days selected';
    }
    return days.join(' | ');
  }

  Map<String, List<String>> _getTimesForSelectedDays(Schedule schedule) {
    Map<String, List<String>> dailyTimes = {};
    final Map<String, List<String>> scheduleMap = {
      'sunday': schedule.sunday,
      'monday': schedule.monday,
      'tuesday': schedule.tuesday,
      'wednesday': schedule.wednesday,
      'thursday': schedule.thursday,
      'friday': schedule.friday,
      'saturday': schedule.saturday,
    };

    for (var day in widget.selectedDaysPerWeek) {
      final dayKey = day.toLowerCase();
      // Use the map to get the full day name
      final fullDayName = _abbreviatedToFullDayName(dayKey);
      if (scheduleMap.containsKey(fullDayName)) {
        dailyTimes[fullDayName] = scheduleMap[fullDayName]!
            .map((timeString) {
          try {
            final dateTime = DateTime.parse(timeString);
            return DateFormat.jm().format(dateTime);
          } catch (e) {
            return timeString;
          }
        }).toList();
      }
    }
    return dailyTimes;
  }

  String _abbreviatedToFullDayName(String abbreviatedDay) {
    switch (abbreviatedDay) {
      case 'mon': return 'monday';
      case 'tue': return 'tuesday';
      case 'wed': return 'wednesday';
      case 'thu': return 'thursday';
      case 'fri': return 'friday';
      case 'sat': return 'saturday';
      case 'sun': return 'sunday';
      default: return abbreviatedDay;
    }
  }

  Widget _buildNextButton(bool isSmallScreen) {
    return Center(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.only(left: 85.0, top: 10.0, right: 10.0),
          child: Center(
            child: Center(
              child: Row(
                children: [
                  SizedBox(width: 10),
                  Center(
                    child: SizedBox(
                      width: 160,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: () {
                          // Corrected: Pass the points to the onNext callback
                          widget.onNext(_selectedPoints);
                        },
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
                              color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
                      style: TextStyle(color: ColorManager.blue, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _buildPickUpDropOffAddresses(),
              const SizedBox(height: 30),
              buildAvaliableDepartureSection(isSmallScreen),
              const SizedBox(height: 15),
              buildAvaliableReturnSection(isSmallScreen),
              const SizedBox(height: 15),
            ]
        )
    );
  }

  Widget _buildRouteCard({
    required int routeNumber,
    required String days,
    required String pickUpPoint,
    required Map<String, List<String>> departureTimesByDay,
    required Map<String, List<String>> returnTimesByDay,
    required bool isSmallScreen,
    String? selectedDepartureTime,
    String? selectedReturnTime,
    required ValueChanged<String> onDepartureTimeSelected,
    required ValueChanged<String> onReturnTimeSelected,
    required VoidCallback onCustomize,
    required bool isDepartureCard,
    required List<Point> points, // Add points parameter
  }) {
    final bool isThisRouteSelected = isDepartureCard
        ? _selectedDepartureRoute == routeNumber
        : _selectedReturnRoute == routeNumber;

    return Center(
      child: SizedBox(
        width: 572,
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          color: ColorManager.lightBlue1,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset('assets/images/png/route.png',
                        color: ColorManager.black, width: 24, height: 24,),
                      const SizedBox(width: 8),
                      Text(
                        'Route $routeNumber',
                        style: TextStyle(
                            fontSize: isSmallScreen ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: ColorManager.darkGray),
                      ),
                      const Spacer(),
                      Radio<int>(
                        value: routeNumber,
                        groupValue: isDepartureCard ? _selectedDepartureRoute : _selectedReturnRoute,
                        onChanged: (int? value) {
                          setState(() {
                            if (isDepartureCard) {
                              _selectedDepartureRoute = value;
                              _selectedDepartureTimes.clear();
                              // Update selected points here
                              final selectedRoute = _departureRoutes.firstWhere((r) => r.id == value);
                              _selectedPoints = selectedRoute.points;
                            } else {
                              _selectedReturnRoute = value;
                              _selectedReturnTimes.clear();
                              // Update selected points here
                              final selectedRoute = _returnRoutes.firstWhere((r) => r.id == value);
                              _selectedPoints = selectedRoute.points;
                            }
                          });
                          debugPrint('Route $value selected!');
                        },
                        activeColor: ColorManager.blue,
                      ),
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
                    'Days: $days',
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 14,
                        color: ColorManager.darkGray),
                  ),
                  Text(
                    'Pick-Up Point: ${widget.pickUpAddress}',
                    style: TextStyle(fontSize: isSmallScreen ? 13 : 14,
                        color: ColorManager.darkGray),
                  ),
                  const SizedBox(height: 15),
                  if (isDepartureCard)
                    _buildDailyTimeSections(
                      dailyTimes: departureTimesByDay,
                      isSmallScreen: isSmallScreen,
                      selectedTimeForRoute: selectedDepartureTime, // MODIFIED LINE
                      onTimeSelected: (time) => onDepartureTimeSelected(time),
                      isEnabled: isThisRouteSelected,
                    ),
                  if (!isDepartureCard)
                    _buildDailyTimeSections(
                      dailyTimes: returnTimesByDay,
                      isSmallScreen: isSmallScreen,
                      selectedTimeForRoute: selectedReturnTime, // MODIFIED LINE
                      onTimeSelected: (time) => onReturnTimeSelected(time),
                      isEnabled: isThisRouteSelected,
                    ),
                  if (isThisRouteSelected)
                    const SizedBox(height: 20),
                  if (isThisRouteSelected)
                    Center(
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: onCustomize,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorManager.lightBlue1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            'Customize',
                            style: TextStyle(
                              fontSize: isSmallScreen ? 16 : 18,
                              color: ColorManager.blue,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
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
                  backgroundColor: isSelected
                      ? ColorManager.blue
                      : Colors.transparent,
                  side: BorderSide(
                    color: isSelected
                        ? ColorManager.blue
                        : ColorManager.darkGray.withOpacity(0.5),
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
                    color: isSelected
                        ? Colors.white
                        : ColorManager.darkGray.withOpacity(0.7),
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

  Widget _buildDailyTimeSections({
    required Map<String, List<String>> dailyTimes,
    required bool isSmallScreen,
    required String? selectedTimeForRoute, // MODIFIED LINE
    required ValueChanged<String> onTimeSelected,
    required bool isEnabled,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: dailyTimes.entries.map((entry) {
        final day = entry.key;
        final times = entry.value;

        if (times.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$day Times',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isSmallScreen ? 14 : 16,
                  color: ColorManager.darkGray,
                ),
              ),
              const SizedBox(height: 8),
              _buildTimeButtons(
                times: times,
                isSmallScreen: isSmallScreen,
                selectedTime: selectedTimeForRoute, // MODIFIED LINE
                onTimeSelected: onTimeSelected,
                isEnabled: isEnabled,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;
    final double horizontalPadding = 0;
    final double verticalPadding = isSmallScreen ? 12.0 : 20.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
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
          if (_isLoading)
            Center(child: CircularProgressIndicator())
          else if (_errorMessage != null)
            Center(child: Text(_errorMessage!))
          else if (_areAllFieldsValid())
              _buildNextButton(isSmallScreen),
          SizedBox(height: isSmallScreen ? 15 : 20),
        ],
      ),
    );
  }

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
                const SizedBox(height: 4),
                Text(
                  widget.pickUpAddress,
                  style: TextStyle(fontSize: 14,
                      color: ColorManager.black,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                const SizedBox(height: 10),
                Text(
                  widget.dropOffAddress,
                  style: TextStyle(fontSize: 14,
                      color: ColorManager.black,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAvaliableDepartureSection(bool isSmallScreen) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isAvaliableDepartureExpanded = !_isAvaliableDepartureExpanded;
        });
      },
      child: SizedBox(
        width: 430,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 15.0),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Available Departure Routes | ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ColorManager.black,
                            ),
                          ),
                          TextSpan(
                            text: 'Standard Times',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w300,
                              color: ColorManager.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _isAvaliableDepartureExpanded
                          ? Icons.expand_less
                          : Icons.expand_more,
                      color: ColorManager.blue,
                    ),
                  ],
                ),
              ),
              if (_isAvaliableDepartureExpanded && !_isLoading && _errorMessage == null)
                Column(
                  children: [
                    const SizedBox(height: 15),
                    ..._departureRoutes.map((route) {
                      final departureTimesByDay = _getTimesForSelectedDays(route.schedule);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: _buildRouteCard(
                          routeNumber: route.id,
                          days: _formatDaysForDisplay(widget.selectedDaysPerWeek),
                          pickUpPoint: widget.pickUpAddress,
                          departureTimesByDay: departureTimesByDay,
                          returnTimesByDay: {},
                          isSmallScreen: isSmallScreen,
                          selectedDepartureTime: _selectedDepartureTimes[route.id],
                          selectedReturnTime: null,
                          onDepartureTimeSelected: (time) {
                            setState(() {
                              _selectedDepartureTimes[route.id] = time;
                              _selectedDepartureRoute = route.id;
                            });
                          },
                          onReturnTimeSelected: (time) {},
                          onCustomize: () {
                            widget.onCustomize(route.id, widget.pickUpAddress, widget.selectedDaysPerWeek);
                          },
                          isDepartureCard: true,
                          points: route.points,
                        ),
                      );
                    }).toList(),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildAvaliableReturnSection(bool isSmallScreen) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isAvaliableReturnExpanded = !_isAvaliableReturnExpanded;
        });
      },
      child: SizedBox(
        width: 418,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 15.0),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(15.0),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Available Return Routes | ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: ColorManager.black,
                            ),
                          ),
                          TextSpan(
                            text: 'Standard Times',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w300,
                              color: ColorManager.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _isAvaliableReturnExpanded
                          ? Icons.expand_less
                          : Icons.expand_more,
                      color: ColorManager.blue,
                    ),
                  ],
                ),
              ),
              if (_isAvaliableReturnExpanded && !_isLoading && _errorMessage == null)
                Column(
                  children: [
                    const SizedBox(height: 15),
                    ..._returnRoutes.map((route) {
                      final returnTimesByDay = _getTimesForSelectedDays(route.schedule);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: _buildRouteCard(
                          routeNumber: route.id,
                          days: _formatDaysForDisplay(widget.selectedDaysPerWeek),
                          pickUpPoint: widget.pickUpAddress,
                          departureTimesByDay: {},
                          returnTimesByDay: returnTimesByDay,
                          isSmallScreen: isSmallScreen,
                          selectedDepartureTime: null,
                          selectedReturnTime: _selectedReturnTimes[route.id],
                          onDepartureTimeSelected: (time) {},
                          onReturnTimeSelected: (time) {
                            setState(() {
                              _selectedReturnTimes[route.id] = time;
                              _selectedReturnRoute = route.id;
                            });
                          },
                          onCustomize: () {
                            widget.onCustomize(route.id, widget.pickUpAddress, widget.selectedDaysPerWeek);
                          },
                          isDepartureCard: false,
                          points: route.points,
                        ),
                      );
                    }).toList(),
                  ],
                ),
            ],
          ),
        ),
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