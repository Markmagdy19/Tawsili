// route_time_confirmation.dart
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../resources/color_manager.dart';
import '../API/route-api-service.dart';

class RouteTimeConfirmationContent extends ConsumerStatefulWidget {

  final Function(Map<String, Object>) onNext;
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
  ConsumerState<RouteTimeConfirmationContent> createState() => _RouteTimeConfirmationContentState();
}



class RouteSelections {
  Map<int, Map<String, String?>> selectedDepartureTimes;
  Map<int, Map<String, String?>> selectedReturnTimes;

  RouteSelections({
    required this.selectedDepartureTimes,
    required this.selectedReturnTimes,
  });
}

class _RouteTimeConfirmationContentState extends ConsumerState<RouteTimeConfirmationContent> {
  final double _smallScreenBreakpoint = 600.0;
  bool _isAvaliableDepartureExpanded = true;
  bool _isAvaliableReturnExpanded = true;
  int? _selectedDepartureRoute;
  int? _selectedReturnRoute;

  final Map<int, String?> _selectedDepartureTimes = {};
  final Map<int, String?> _selectedReturnTimes = {};

  bool _isLoading = true;
  String? _errorMessage;
  List<Routes> _departureRoutes = [];
  List<Routes> _returnRoutes = [];

  List<Point> _selectedDeparturePoints = [];

  late final RouteApiService _routeApiService;

  @override
  void initState() {
    super.initState();
    _routeApiService = ref.read(routeApiServiceProvider);
    _fetchRoutes();
  }

  Future<void> _fetchRoutes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final daysForApi = widget.selectedDaysPerWeek.map((day) {
        return _abbreviatedToFullDayName(day.toLowerCase());
      }).toList();

      final response = await _routeApiService.fetchUniversityRoutes(
        pickUpLat: widget.pickUpLat,
        pickUpLng: widget.pickUpLng,
        dropOffLat: widget.dropOffLat,
        dropOffLng: widget.dropOffLng,
        days: daysForApi,
      );
      setState(() {
        _departureRoutes = response.departureRoutes;
        _returnRoutes = response.returnRoutes;
        _isLoading = false;
        if (_departureRoutes.isNotEmpty) {
          _selectedDeparturePoints = _departureRoutes.first.points;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  bool areAllFieldsValid() {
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

  String _abbreviatedToFullDayName(String abbreviatedDay) {
    switch (abbreviatedDay.toLowerCase()) {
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
        child: SizedBox(
          width: 160,
          height: 60,
          child: ElevatedButton(
            onPressed: () {
              if (!areAllFieldsValid()) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please select a departure and return route and time.')),
                );
                return;
              }

              final selectedDepartureRouteData = _departureRoutes.firstWhere((r) => r.id == _selectedDepartureRoute!);
              final selectedReturnRouteData = _returnRoutes.firstWhere((r) => r.id == _selectedReturnRoute!);

              final int departureRouteId = selectedDepartureRouteData.id;
              final int returnRouteId = selectedReturnRouteData.id;
              final int departurePickUpId = selectedDepartureRouteData.points.first.id;

              final int departureDropOffId = selectedDepartureRouteData.points.last.id;
              final int returnPickUpId = selectedReturnRouteData.points.first.id;
              final int returnDropOffId = selectedReturnRouteData.points.last.id;

              final selectedDepartureTime = _selectedDepartureTimes[_selectedDepartureRoute!]!;
              final departureSchedule = {
                for (var day in widget.selectedDaysPerWeek)
                  _abbreviatedToFullDayName(day): selectedDepartureTime
              };

              final selectedReturnTime = _selectedReturnTimes[_selectedReturnRoute!]!;
              final returnSchedule = {
                for (var day in widget.selectedDaysPerWeek)
                  _abbreviatedToFullDayName(day): selectedReturnTime
              };

              final Map<String, Object> selectionData = {
                'departureRouteId': departureRouteId,
                'departurePickUpId': departurePickUpId,
                'departureDropOffId': departureDropOffId,
                'departureSchedule': departureSchedule,
                'returnRouteId': returnRouteId,
                'returnPickUpId': returnPickUpId,
                'returnDropOffId': returnDropOffId,
                'returnSchedule': returnSchedule,
                'points': _selectedDeparturePoints,
              };

              widget.onNext(selectionData);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorManager.blue,
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 15),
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
                    onPressed: widget.onChangeDestination,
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

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDestinationSection(isSmallScreen),
          const Divider(
            height: 28,
            thickness: 1,
            indent: 20,
            endIndent: 20,
            color: ColorManager.divider,
          ),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_errorMessage != null)
            Center(child: Text(_errorMessage!))
          else if (_departureRoutes.isNotEmpty && _returnRoutes.isNotEmpty)
              Padding(
                  padding: const EdgeInsets.only(top: 15.0),
                  child: _buildNextButton(isSmallScreen)
              )
            else if (!_isLoading)
                Center(
                  child: Text(
                    "No routes available for the selected destination and days.",
                    style: TextStyle(color: ColorManager.darkGray, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
          const SizedBox(height: 20),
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
              SizedBox(height: 50, child: CustomPaint(painter: DashedLinePainter())),
              Icon(Icons.circle, color: ColorManager.blue, size: 10),
            ],
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(widget.pickUpAddress, style: TextStyle(fontSize: 14, color: ColorManager.black, fontWeight: FontWeight.w700)),
                const SizedBox(height: 26),
                Text(widget.dropOffAddress, style: TextStyle(fontSize: 14, color: ColorManager.black, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAvaliableDepartureSection(bool isSmallScreen) {
    return GestureDetector(
      onTap: () => setState(() => _isAvaliableDepartureExpanded = !_isAvaliableDepartureExpanded),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 15.0),
        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(15.0)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(text: 'Available Departure Routes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ColorManager.black)),
                    ],
                  ),
                ),
                Icon(_isAvaliableDepartureExpanded ? Icons.expand_less : Icons.expand_more, color: ColorManager.blue),
              ],
            ),
            if (_isAvaliableDepartureExpanded && !_isLoading && _errorMessage == null)
              Padding(
                padding: const EdgeInsets.only(top: 15.0),
                child: Column(
                  children: _departureRoutes.isEmpty
                      ? [const Text("No departure routes found.")]
                      : _departureRoutes.map((route) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: RouteCard(
                        route: route,
                        isSelected: _selectedDepartureRoute == route.id,
                        pickUpPoint: widget.pickUpAddress,
                        isSmallScreen: isSmallScreen,
                        standardTimes: route.standardTimes,
                        selectedTime: _selectedDepartureTimes[route.id],
                        onTimeSelected: (time) {
                          setState(() {
                            _selectedDepartureRoute = route.id;
                            _selectedDepartureTimes[route.id] = time;
                            _selectedDeparturePoints = route.points;
                          });
                        },
                        onCustomize: () => widget.onCustomize(route.id, widget.pickUpAddress, widget.selectedDaysPerWeek),
                        isDepartureCard: true,
                        points: route.points,
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildAvaliableReturnSection(bool isSmallScreen) {
    return GestureDetector(
      onTap: () => setState(() => _isAvaliableReturnExpanded = !_isAvaliableReturnExpanded),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 15.0),
        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(15.0)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(text: 'Available Return Routes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ColorManager.black)),
                    ],
                  ),
                ),
                Icon(_isAvaliableReturnExpanded ? Icons.expand_less : Icons.expand_more, color: ColorManager.blue),
              ],
            ),
            if (_isAvaliableReturnExpanded && !_isLoading && _errorMessage == null)
              Padding(
                padding: const EdgeInsets.only(top: 15.0),
                child: Column(
                  children: _returnRoutes.isEmpty
                      ? [const Text("No return routes found.")]
                      : _returnRoutes.map((route) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15.0),
                      child: RouteCard(
                        route: route,
                        isSelected: _selectedReturnRoute == route.id,
                        pickUpPoint: widget.pickUpAddress,
                        isSmallScreen: isSmallScreen,
                        standardTimes: route.standardTimes,
                        selectedTime: _selectedReturnTimes[route.id],
                        onTimeSelected: (time) {
                          setState(() {
                            _selectedReturnRoute = route.id;
                            _selectedReturnTimes[route.id] = time;
                          });
                        },
                        onCustomize: () => widget.onCustomize(route.id, widget.pickUpAddress, widget.selectedDaysPerWeek),
                        isDepartureCard: false,
                        points: route.points,
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class RouteCard extends StatefulWidget {
  final Routes route;
  final bool isSelected;
  final String pickUpPoint;
  final bool isSmallScreen;
  final VoidCallback onCustomize;
  final bool isDepartureCard;
  final List<Point> points;
  final List<dynamic> standardTimes;
  final String? selectedTime;
  final Function(String time) onTimeSelected;


  const RouteCard({
    super.key,
    required this.route,
    required this.isSelected,
    required this.pickUpPoint,
    required this.isSmallScreen,
    required this.onCustomize,
    required this.isDepartureCard,
    required this.points,
    required this.standardTimes,
    required this.selectedTime,
    required this.onTimeSelected,
  });

  @override
  _RouteCardState createState() => _RouteCardState();
}

class _RouteCardState extends State<RouteCard> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 572,
        child: InkWell(
          onTap: () {
            if (!widget.isSelected) {
              if (widget.standardTimes.isNotEmpty) {
                try {
                  final firstTimeRaw = widget.standardTimes.first as String;
                  final dateTime = DateTime.parse(firstTimeRaw);
                  final formattedTime = DateFormat.jm().format(dateTime);
                  widget.onTimeSelected(formattedTime);
                } catch (e) {
                  final firstTime = widget.standardTimes.first.toString();
                  widget.onTimeSelected(firstTime);
                }
              }
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Card(
            elevation: widget.isSelected ? 8 : 2,
            shadowColor: ColorManager.blue.withOpacity(0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide.none,
            ),
            color: ColorManager.lightBlue1,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset('assets/images/png/route.png', color: widget.isSelected ? ColorManager.blue: ColorManager.darkGray,width: 24, height: 24,),
                      const SizedBox(width: 8),
                      Text(
                        widget.route.name,
                        style: TextStyle(
                            fontSize: widget.isSmallScreen ? 16 : 18,
                            fontWeight: FontWeight.bold,
                            color: widget.isSelected ? ColorManager.blue: ColorManager.darkGray),
                      ),
                      const Spacer(),
                      Radio<int>(
                        value: widget.route.id,
                        groupValue: widget.isSelected ? widget.route.id : null,
                        onChanged: (int? value) {
                          if (widget.standardTimes.isNotEmpty) {
                            try {
                              final firstTimeRaw = widget.standardTimes.first as String;
                              final dateTime = DateTime.parse(firstTimeRaw);
                              final formattedTime = DateFormat.jm().format(dateTime);
                              widget.onTimeSelected(formattedTime);
                            } catch (e) {
                              final firstTime = widget.standardTimes.first.toString();
                              widget.onTimeSelected(firstTime);
                            }
                          }
                        },
                        activeColor: ColorManager.blue,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 32.0),
                    child: GestureDetector(
                      onTap: () { debugPrint('View Route ${widget.route.id} Tapped!'); },
                      child: Text(
                        'View Route',
                        style: TextStyle(
                            color: ColorManager.blue,
                            decoration: TextDecoration.underline,
                            fontSize: widget.isSmallScreen ? 13 : 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 32.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Days: ${_formatDaysForDisplay(widget.route.schedule)}', style: TextStyle(fontSize: widget.isSmallScreen ? 13 : 14, color: ColorManager.darkGray,fontWeight: FontWeight.bold)),
                        Text('Pick-Up Point: ${widget.pickUpPoint}', style: TextStyle(fontSize: widget.isSmallScreen ? 13 : 14, color: ColorManager.darkGray, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  _buildStandardTimesSection(
                    standardTimes: widget.standardTimes,
                    isSmallScreen: widget.isSmallScreen,
                    selectedTime: widget.selectedTime,
                    onTimeSelected: widget.onTimeSelected,
                    isEnabled: widget.isSelected,
                    isDeparture: widget.isDepartureCard,
                  ),
                  if (widget.isSelected) ...[
                    const SizedBox(height: 20),
                    Center(
                      child: SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: widget.onCustomize,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorManager.lightBlue1,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: BorderSide(color: ColorManager.blue, width: 1.5)
                            ),
                          ),
                          child: Text(
                            'Customize',
                            style: TextStyle(
                                fontSize: widget.isSmallScreen ? 16 : 18,
                                color: ColorManager.blue,
                                fontWeight: FontWeight.bold
                            ),
                          ),
                        ),
                      ),
                    ),
                  ]
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDaysForDisplay(Schedule schedule) {
    List<String> days = [];
    if (schedule.monday.isNotEmpty) days.add('Mon');
    if (schedule.tuesday.isNotEmpty) days.add('Tue');
    if (schedule.wednesday.isNotEmpty) days.add('Wed');
    if (schedule.thursday.isNotEmpty) days.add('Thu');
    if (schedule.friday.isNotEmpty) days.add('Fri');
    if (schedule.saturday.isNotEmpty) days.add('Sat');
    if (schedule.sunday.isNotEmpty) days.add('Sun');

    if (days.isEmpty) {
      return 'No available days';
    }
    return days.join(' | ');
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
                  backgroundColor: isSelected ? ColorManager.blue : Colors.transparent,
                  side: BorderSide(
                    color: isEnabled ? ColorManager.blue : ColorManager.darkGray.withOpacity(0.5),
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
                    color: isEnabled
                        ? (isSelected ? Colors.white : ColorManager.blue)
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

  Widget _buildStandardTimesSection({
    required List<dynamic> standardTimes,
    required bool isSmallScreen,
    required String? selectedTime,
    required Function(String time) onTimeSelected,
    required bool isEnabled,
    required bool isDeparture,
  }) {
    final formattedTimes = standardTimes.map((timeString) {
      try {
        final dateTime = DateTime.parse(timeString as String);
        return DateFormat.jm().format(dateTime);
      } catch (e) {
        return timeString.toString();
      }
    }).toList();

    if (formattedTimes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(left: 32.0),
        child: Text(
          "No standard times available for this route.",
          style: TextStyle(color: ColorManager.darkGray, fontStyle: FontStyle.italic),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(left: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isDeparture ? Icons.arrow_forward : Icons.arrow_back,
                color: ColorManager.darkGray,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                isDeparture ? 'Departure Times' : 'Return Times',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: isSmallScreen ? 14 : 16,
                  color: ColorManager.darkGray,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildTimeButtons(
            times: formattedTimes,
            isSmallScreen: isSmallScreen,
            selectedTime: selectedTime,
            onTimeSelected: (time) => onTimeSelected(time),
            isEnabled: isEnabled,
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