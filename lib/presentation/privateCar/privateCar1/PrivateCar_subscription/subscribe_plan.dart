import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../live_tracking/map.dart';
import '../../../map/search_location_screen.dart';

class SubscriptionPlanContent extends StatefulWidget {
  final Function({
  required String pickUpAddress,
  required String dropOffAddress,
  required String pickUpTime,
  required String dropOffTime,
  required List<Map<String, String>> selectedDaysPerWeek,
  })? onNext; // Modified to pass data

  const SubscriptionPlanContent({Key? key, this.onNext}) : super(key: key);

  @override
  State<SubscriptionPlanContent> createState() =>
      _SubscriptionPlanContentState();
}

class _SubscriptionPlanContentState extends State<SubscriptionPlanContent> {
  Set<DateTime> _selectedDates = {};
  DateTime _displayedMonth = DateTime.now();
  final TextEditingController _homeAddressController = TextEditingController(
    text: '',
  );
  final TextEditingController _dropOffLocationController =
  TextEditingController();
  TimeOfDay _pickUpTime = TimeOfDay(hour: 12, minute: 0);
  TimeOfDay _dropOffTime = TimeOfDay(hour: 12, minute: 0);

  // Define breakpoints for small vs. large screens
  static const double _smallScreenBreakpoint = 600.0;

  @override
  void initState() {
    super.initState();
    _homeAddressController.addListener(_validateInputs);
    _dropOffLocationController.addListener(_validateInputs);
  }

  @override
  void dispose() {
    _homeAddressController.removeListener(_validateInputs);
    _dropOffLocationController.removeListener(_validateInputs);
    _homeAddressController.dispose();
    _dropOffLocationController.dispose();
    super.dispose();
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  void _adjustTime(
      TimeOfDay currentTime,
      String segment,
      int change,
      Function(TimeOfDay) updateState,
      ) {
    int newHour = currentTime.hour;
    int newMinute = currentTime.minute;

    if (segment == 'hour') {
      int currentHour12 = currentTime.hourOfPeriod;
      bool isAm = currentTime.period == DayPeriod.am;

      currentHour12 += change;

      if (currentHour12 > 12) {
        currentHour12 = 1;
      } else if (currentHour12 < 1) {
        currentHour12 = 12;
      }

      if (isAm) {
        newHour = (currentHour12 == 12) ? 0 : currentHour12;
      } else {
        newHour =
        (currentHour12 == 12) ? 12 : currentHour12 + 12;
      }
    } else if (segment == 'minute') {
      newMinute = (currentTime.minute + change) % 60;
      if (newMinute < 0) newMinute += 60;
    } else if (segment == 'period') {
      newHour = (currentTime.hour >= 12)
          ? currentTime.hour - 12
          : currentTime.hour + 12;
    }
    updateState(TimeOfDay(hour: newHour, minute: newMinute));
  }

  bool _areAllFieldsValid() {
    return _homeAddressController.text.isNotEmpty &&
        _dropOffLocationController.text.isNotEmpty &&
        _selectedDates.isNotEmpty;
  }

  void _validateInputs() {
    setState(() {});
  }

  // Helper to format selected dates into the desired string format
  List<Map<String, String>> _formatSelectedDates() {
    if (_selectedDates.isEmpty) {
      return [];
    }

    // Sort the selected dates
    final sortedDates = _selectedDates.toList()..sort();

    // Group dates by week
    final Map<int, List<DateTime>> datesByWeek = {};
    for (final date in sortedDates) {
      // Using a simple week calculation. For more precise week numbers (e.g., ISO 8601),
      // consider a dedicated package or more complex logic.
      final weekOfYear =
      (date.difference(DateTime(date.year, 1, 1)).inDays / 7).ceil();
      datesByWeek.putIfAbsent(weekOfYear, () => []).add(date);
    }

    final List<Map<String, String>> formattedWeeks = [];
    int weekCounter = 1;

    for (final entry in datesByWeek.entries) {
      final weekDates = entry.value;
      final dateFormat = DateFormat.d(); // For just the day number
      final monthFormat = DateFormat.MMM(); // For the month abbreviation
      final yearFormat = DateFormat.y(); // For the year

      String daysSummary = '';
      if (weekDates.length == 1) {
        daysSummary =
        '1 Day: ${dateFormat.format(weekDates.first)} ${monthFormat.format(weekDates.first)}, ${yearFormat.format(weekDates.first)}';
      } else {
        // Check for consecutive dates
        bool consecutive = true;
        for (int i = 0; i < weekDates.length - 1; i++) {
          if (weekDates[i].add(const Duration(days: 1)) != weekDates[i + 1]) {
            consecutive = false;
            break;
          }
        }

        if (consecutive) {
          daysSummary =
          '${weekDates.length} Days: ${dateFormat.format(weekDates.first)} to ${dateFormat.format(weekDates.last)} ${monthFormat.format(weekDates.first)}, ${yearFormat.format(weekDates.first)}';
        } else {
          // Format as individual dates if not consecutive
          daysSummary =
          '${weekDates.length} Days: ${weekDates.map((d) => '${dateFormat.format(d)} ${monthFormat.format(d)}').join(', ')}, ${yearFormat.format(weekDates.first)}';
        }
      }

      // Add ordinal suffix (st, nd, rd, th) to week number
      String weekSuffix;
      if (weekCounter % 10 == 1 && weekCounter % 100 != 11) {
        weekSuffix = 'st';
      } else if (weekCounter % 10 == 2 && weekCounter % 100 != 12) {
        weekSuffix = 'nd';
      } else if (weekCounter % 10 == 3 && weekCounter % 100 != 13) {
        weekSuffix = 'rd';
      } else {
        weekSuffix = 'th';
      }

      formattedWeeks.add({
        'week': '${weekCounter}$weekSuffix Week',
        'days': daysSummary,
      });
      weekCounter++;
    }
    return formattedWeeks;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;

    // Dynamic padding based on screen size
    final double horizontalPadding = isSmallScreen ? 12.0 : 24.0;
    final double verticalPadding = isSmallScreen ? 12.0 : 20.0;
    final double dividerHeight = isSmallScreen ? 25.0 : 30.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding, vertical: verticalPadding),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
          MediaQuery.of(context).size.height - (verticalPadding * 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPlanDetails(isSmallScreen),
            Divider(height: dividerHeight, thickness: 1),
            _buildDestinationSection(isSmallScreen),
            Divider(height: dividerHeight, thickness: 1),
            _buildPickYourDaysCalendar(isSmallScreen),
            Divider(height: dividerHeight, thickness: 1),
            _buildSetYourFixedTime(isSmallScreen),
            Divider(height: dividerHeight, thickness: 1),
            _buildNoteSection(isSmallScreen),
            Divider(height: dividerHeight, thickness: 1),
            if (_areAllFieldsValid()) _buildNextButton(isSmallScreen),
            SizedBox(height: isSmallScreen ? 15 : 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanDetails(bool isSmallScreen) {
    // Dynamic font sizes
    final double titleFontSize = isSmallScreen ? 15 : 18;
    final double subtitleFontSize = isSmallScreen ? 13 : 15;
    final double iconSize = isSmallScreen ? 20 : 24;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monthly',
                style: TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(width: isSmallScreen ? 4 : 5),
              Text(
                'Subscription',
                style: TextStyle(fontSize: subtitleFontSize, color: Colors.black),
              ),
              SizedBox(height: isSmallScreen ? 2 : 3),
              Text(
                'package price',
                style: TextStyle(fontSize: subtitleFontSize, color: Colors.black),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.radio_button_checked,
            color: Colors.blue,
            size: iconSize,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildDestinationSection(bool isSmallScreen) {
    // Dynamic font sizes and spacing
    final double titleFontSize = isSmallScreen ? 15 : 18;
    final double fieldSpacing = isSmallScreen ? 12 : 15;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Destination',
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 8 : 10),
        _buildDestinationInputField(
          controller: _homeAddressController,
          hintText: 'Enter Pick-up Location',
          readOnly: false,
          isSmallScreen: isSmallScreen, // Pass screen size info
          onLocationIconTap: () async {
            final String? selectedAddress = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MapSScreen(),
              ),
            );
            if (selectedAddress != null) {
              _homeAddressController.text = selectedAddress;
            }
          },
        ),
        SizedBox(height: fieldSpacing),
        _buildDestinationInputField(
          controller: _dropOffLocationController,
          hintText: 'Enter Drop-off Location',
          readOnly: false,
          isSmallScreen: isSmallScreen, // Pass screen size info
          onLocationIconTap: () async {
            final String? selectedAddress = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MapSScreen(),
              ),
            );
            if (selectedAddress != null) {
              _dropOffLocationController.text = selectedAddress;
            }
          },
        ),
        SizedBox(height: isSmallScreen ? 8 : 10),
      ],
    );
  }

  Widget _buildDestinationInputField({
    required TextEditingController controller,
    required String hintText,
    bool readOnly = false,
    String? initialValue,
    VoidCallback? onLocationIconTap,
    required bool isSmallScreen, // New parameter
  }) {
    if (initialValue != null && controller.text.isEmpty) {
      controller.text = initialValue;
    }

    final double horizontalPadding = isSmallScreen ? 12 : 15;
    final double borderRadius = isSmallScreen ? 12 : 15;
    final double fontSize = isSmallScreen ? 13 : 14;
    final double iconSize = isSmallScreen ? 20 : 24;
    final double contentVerticalPadding = isSmallScreen ? 10 : 12;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(isSmallScreen ? 0.03 : 0.05),
            spreadRadius: 1,
            blurRadius: isSmallScreen ? 2 : 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          suffixIcon: IconButton(
            icon: Icon(Icons.location_on_outlined, color: Colors.grey, size: iconSize),
            onPressed: onLocationIconTap,
          ),
          contentPadding: EdgeInsets.symmetric(vertical: contentVerticalPadding),
        ),
        style: TextStyle(fontSize: fontSize),
        cursorColor: Colors.blue,
      ),
    );
  }

  Widget _buildBulletText(String text, bool isSmallScreen) {
    // Dynamic bullet size and font size
    final double bulletSize = isSmallScreen ? 6 : 8;
    final double fontSize = isSmallScreen ? 12 : 13;
    final double spacing = isSmallScreen ? 6 : 8;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: isSmallScreen ? 3.0 : 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: bulletSize, color: Colors.grey),
          SizedBox(width: spacing),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: fontSize, color: Colors.grey),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPickYourDaysCalendar(bool isSmallScreen) {
    // Dynamic font size and spacing
    final double titleFontSize = isSmallScreen ? 15 : 18;
    final double containerPadding = isSmallScreen ? 12 : 15;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pick Your Days',
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 6 : 8),
        Container(
          padding: EdgeInsets.all(containerPadding),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(isSmallScreen ? 12 : 15),
          ),
          child: Column(
            children: [
              _buildMonthNavigation(isSmallScreen),
              SizedBox(height: isSmallScreen ? 8 : 10),
              _buildDaysOfWeek(isSmallScreen),
              SizedBox(height: isSmallScreen ? 8 : 10),
              _buildCalendarGrid(isSmallScreen),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthNavigation(bool isSmallScreen) {
    // Dynamic icon and font sizes
    final double iconSize = isSmallScreen ? 14 : 16;
    final double monthFontSize = isSmallScreen ? 15 : 16;

    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        IconButton(
          icon: Icon(Icons.arrow_back_ios, size: iconSize, color: Colors.grey),
          onPressed: () {
            setState(() {
              _displayedMonth = DateTime(
                _displayedMonth.year,
                _displayedMonth.month - 1,
                1,
              );
              _validateInputs();
            });
          },
        ),
        Expanded(
          child: Text(
            DateFormat.yMMMM().format(_displayedMonth),
            style: TextStyle(
              fontSize: monthFontSize,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.arrow_forward_ios,
            size: iconSize,
            color: Colors.grey,
          ),
          onPressed: () {
            setState(() {
              _displayedMonth = DateTime(
                _displayedMonth.year,
                _displayedMonth.month + 1,
                1,
              );
              _validateInputs();
            });
          },
        ),
      ],
    );
  }

  Widget _buildDaysOfWeek(bool isSmallScreen) {
    // Dynamic font size and width
    final double fontSize = isSmallScreen ? 11 : 12;
    final double width = isSmallScreen ? 28 : 32;

    final List<String> daysOfWeek = [
      'SUN',
      'MON',
      'TUE',
      'WED',
      'THU',
      'FRI',
      'SAT',
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: daysOfWeek.map((day) {
        final bool isWeekend = day == 'SAT' || day == 'SUN';
        return SizedBox(
          width: width,
          child: Text(
            day,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: fontSize,
              color: isWeekend ? Colors.black : Colors.black,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarGrid(bool isSmallScreen) {
    final int daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final int firstDayOfWeek =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday % 7;

    List<Widget> dayWidgets = [];

    for (int i = 0; i < firstDayOfWeek; i++) {
      dayWidgets.add(const SizedBox.shrink());
    }

    // Dynamic margin, border radius, and font size for calendar days
    final double dayMargin = isSmallScreen ? 1.5 : 2;
    final double dayBorderRadius = isSmallScreen ? 6 : 8;
    final double dayFontSize = isSmallScreen ? 13 : 14;
    final double axisSpacing = isSmallScreen ? 3 : 4;

    for (int day = 1; day <= daysInMonth; day++) {
      final DateTime currentDay = _normalizeDate(DateTime(
        _displayedMonth.year,
        _displayedMonth.month,
        day,
      ));

      final bool isToday = currentDay == _normalizeDate(DateTime.now());
      final bool isWeekendDay =
          currentDay.weekday == DateTime.saturday ||
              currentDay.weekday == DateTime.sunday;

      final bool isSelected = _selectedDates.contains(currentDay);

      dayWidgets.add(
        GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedDates.remove(currentDay);
              } else {
                _selectedDates.add(currentDay);
              }
              _validateInputs();
            });
          },
          child: Container(
            margin: EdgeInsets.all(dayMargin),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.blue.shade300
                  : (isToday ? Colors.blue.shade100 : Colors.transparent),
              borderRadius: BorderRadius.circular(dayBorderRadius),
            ),
            alignment: Alignment.center,
            child: Text(
              '$day',
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : (isWeekendDay ? Colors.black : Colors.black),
                fontWeight:
                isSelected || isToday ? FontWeight.bold : FontWeight.normal,
                fontSize: dayFontSize,
              ),
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.0,
        mainAxisSpacing: axisSpacing,
        crossAxisSpacing: axisSpacing,
      ),
      itemCount: dayWidgets.length,
      itemBuilder: (context, index) => dayWidgets[index],
    );
  }

  Widget _buildSetYourFixedTime(bool isSmallScreen) {
    // Dynamic font size and spacing
    final double titleFontSize = isSmallScreen ? 15 : 18;
    final double cardSpacing = isSmallScreen ? 8 : 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set Your Fixed Time',
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: isSmallScreen ? 8 : 10),
        Row(
          children: [
            Expanded(
              child: _buildTimePickerCard(
                title: 'Pick-Up Time',
                time: _pickUpTime,
                onTimeChanged: (newTime) {
                  setState(() => _pickUpTime = newTime);
                  _validateInputs();
                },
                isSmallScreen: isSmallScreen, // Pass screen size info
              ),
            ),
            SizedBox(width: cardSpacing),
            Expanded(
              child: _buildTimePickerCard(
                title: 'Drop-Off Time',
                time: _dropOffTime,
                onTimeChanged: (newTime) {
                  setState(() => _dropOffTime = newTime);
                  _validateInputs();
                },
                isSmallScreen: isSmallScreen, // Pass screen size info
              ),
            ),
          ],
        ),
        SizedBox(height: isSmallScreen ? 8 : 10),
        _buildBulletText('Picked Pick-Up Time: ${_pickUpTime.format(context)}', isSmallScreen),
        _buildBulletText(
          'Picked Drop-Off Time: ${_dropOffTime.format(context)}',
          isSmallScreen,
        ),
      ],
    );
  }

  Widget _buildTimePickerCard({
    required String title,
    required TimeOfDay time,
    required Function(TimeOfDay) onTimeChanged,
    required bool isSmallScreen, // New parameter
  }) {
    // Dynamic padding, border radius, font sizes, and shadows
    final double verticalPadding = isSmallScreen ? 8 : 10;
    final double horizontalPadding = isSmallScreen ? 4 : 5;
    final double borderRadius = isSmallScreen ? 12 : 15;
    final double titleFontSize = isSmallScreen ? 14 : 16;
    final double timeSeparatorFontSize = isSmallScreen ? 16 : 18;

    return Container(
      padding: EdgeInsets.symmetric(
          vertical: verticalPadding, horizontal: horizontalPadding),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100.withOpacity(isSmallScreen ? 0.4 : 0.5),
            offset: Offset(isSmallScreen ? 3 : 4, isSmallScreen ? 3 : 4),
            blurRadius: isSmallScreen ? 8 : 10,
            spreadRadius: isSmallScreen ? 0.5 : 1,
          ),
          BoxShadow(
            color: Colors.white.withOpacity(isSmallScreen ? 0.4 : 0.5),
            offset: Offset(isSmallScreen ? -3 : -4, isSmallScreen ? -3 : -4),
            blurRadius: isSmallScreen ? 8 : 10,
            spreadRadius: isSmallScreen ? 0.5 : 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.w600,
              color: Colors.blue.shade800,
            ),
          ),
          SizedBox(height: isSmallScreen ? 8 : 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: _buildTimeUnitController(
                  value: time.hourOfPeriod.toString().padLeft(2, '0'),
                  onIncrement: () => _adjustTime(time, 'hour', 1, onTimeChanged),
                  onDecrement: () => _adjustTime(time, 'hour', -1, onTimeChanged),
                  isSmallScreen: isSmallScreen, // Pass screen size info
                ),
              ),
              Text(
                ':',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: timeSeparatorFontSize),
              ),
              Expanded(
                child: _buildTimeUnitController(
                  value: time.minute.toString().padLeft(2, '0'),
                  onIncrement: () => _adjustTime(time, 'minute', 1, onTimeChanged),
                  onDecrement: () => _adjustTime(time, 'minute', -1, onTimeChanged),
                  isSmallScreen: isSmallScreen, // Pass screen size info
                ),
              ),
              SizedBox(width: isSmallScreen ? 4 : 5),
              Flexible(
                child: _buildAmPmController(
                  value: time.period == DayPeriod.am ? 'AM' : 'PM',
                  onToggle: () => _adjustTime(time, 'period', 1, onTimeChanged),
                  isSmallScreen: isSmallScreen, // Pass screen size info
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeUnitController({
    required String value,
    required VoidCallback onIncrement,
    required VoidCallback onDecrement,
    required bool isSmallScreen, // New parameter
  }) {
    // Dynamic icon size, splash radius, padding, margin, font size, and border radius
    final double iconSize = isSmallScreen ? 18 : 20;
    final double splashRadius = isSmallScreen ? 18 : 20;
    final double horizontalPadding = isSmallScreen ? 3 : 4;
    final double verticalPadding = isSmallScreen ? 1 : 2;
    final double verticalMargin = isSmallScreen ? 1 : 2;
    final double fontSize = isSmallScreen ? 16 : 18;
    final double borderRadius = isSmallScreen ? 5 : 6;

    return Column(
      children: [
        IconButton(
          icon: Icon(
            Icons.keyboard_arrow_up,
            size: iconSize,
            color: Colors.blue,
          ),
          onPressed: onIncrement,
          splashRadius: splashRadius,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
          margin: EdgeInsets.symmetric(vertical: verticalMargin),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Text(
            value,
            style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: iconSize,
            color: Colors.blue,
          ),
          onPressed: onDecrement,
          splashRadius: splashRadius,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildAmPmController({
    required String value,
    required VoidCallback onToggle,
    required bool isSmallScreen, // New parameter
  }) {
    // Dynamic icon size, splash radius, padding, margin, font size, and border radius
    final double iconSize = isSmallScreen ? 18 : 20;
    final double splashRadius = isSmallScreen ? 18 : 20;
    final double horizontalPadding = isSmallScreen ? 3 : 4;
    final double verticalPadding = isSmallScreen ? 3 : 4;
    final double verticalMargin = isSmallScreen ? 1 : 2;
    final double fontSize = isSmallScreen ? 16 : 18;
    final double borderRadius = isSmallScreen ? 5 : 6;

    return Column(
      children: [
        IconButton(
          icon: Icon(
            Icons.keyboard_arrow_up,
            size: iconSize,
            color: Colors.blue,
          ),
          onPressed: onToggle,
          splashRadius: splashRadius,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        GestureDetector(
          onTap: onToggle,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
            margin: EdgeInsets.symmetric(vertical: verticalMargin),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: Text(
              value,
              style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: iconSize,
            color: Colors.blue,
          ),
          onPressed: onToggle,
          splashRadius: splashRadius,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildNoteSection(bool isSmallScreen) {
    // Dynamic padding, border radius, font sizes, and shadows
    final double containerPadding = isSmallScreen ? 12 : 15;
    final double borderRadius = isSmallScreen ? 12 : 15;
    final double titleFontSize = isSmallScreen ? 11 : 12;
    final double contentFontSize = isSmallScreen ? 13 : 14;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(containerPadding),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: Colors.blue.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100.withOpacity(isSmallScreen ? 0.4 : 0.5),
            offset: Offset(isSmallScreen ? 3 : 4, isSmallScreen ? 3 : 4),
            blurRadius: isSmallScreen ? 8 : 10,
            spreadRadius: isSmallScreen ? 0.5 : 1,
          ),
          BoxShadow(
            color: Colors.white.withOpacity(isSmallScreen ? 0.4 : 0.5),
            offset: Offset(isSmallScreen ? -3 : -4, isSmallScreen ? -3 : -4),
            blurRadius: isSmallScreen ? 8 : 10,
            spreadRadius: isSmallScreen ? 0.5 : 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Note!',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          SizedBox(height: isSmallScreen ? 4 : 5),
          Text(
            'The Driver will only waits 15 minutes',
            style: TextStyle(fontSize: contentFontSize, color: Colors.grey.shade700),
            softWrap: true,
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton(bool isSmallScreen) {
    // Dynamic padding and font size for the button
    final double horizontalPadding = isSmallScreen ? 40 : 50;
    final double verticalPadding = isSmallScreen ? 12 : 15;
    final double fontSize = isSmallScreen ? 16 : 18;
    final double borderRadius = isSmallScreen ? 12 : 15;

    return Center(
      child: ElevatedButton(
        onPressed: () {
          // Debug prints, can be removed in production
          print('Next button tapped!');
          print('Selected Pick-Up Time: ${_pickUpTime.format(context)}');
          print('Selected Drop-Off Time: ${_dropOffTime.format(context)}');
          print('Selected Dates:');
          _selectedDates.forEach((date) {
            print('  ${DateFormat.yMMMd().format(date)}');
          });

          // Call the onNext callback with the collected data
          if (widget.onNext != null) {
            widget.onNext!(
              pickUpAddress: _homeAddressController.text,
              dropOffAddress: _dropOffLocationController.text,
              pickUpTime: _pickUpTime.format(context),
              dropOffTime: _dropOffTime.format(context),
              selectedDaysPerWeek: _formatSelectedDates(), // Pass formatted dates
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
        ),
        child: Text(
          'Next',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}