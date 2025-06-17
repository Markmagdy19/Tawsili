import 'package:flutter/material.dart';
import '../../live_tracking/map.dart';

class SubscriptionPlanContent extends StatefulWidget {
  final Function({
  required String pickUpAddress,
  required String dropOffAddress,
  required String pickUpTime,
  required String dropOffTime,
  required List<Map<String, String>> selectedDaysPerWeek,
  })? onNext;

  const SubscriptionPlanContent({Key? key, this.onNext}) : super(key: key);

  @override
  State<SubscriptionPlanContent> createState() =>
      _SubscriptionPlanContentState();
}

class _SubscriptionPlanContentState extends State<SubscriptionPlanContent> {
  Set<String> _selectedDaysOfWeek = {};
  final TextEditingController _homeAddressController = TextEditingController(
    text: '',
  );
  final TextEditingController _dropOffLocationController =
  TextEditingController();
  TimeOfDay _pickUpTime = TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _dropOffTime = TimeOfDay(hour: 12, minute: 0);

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
      newHour = (currentTime.hour + change) % 24;
      if (newHour < 0) newHour += 24;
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
        _selectedDaysOfWeek.isNotEmpty;
  }

  void _validateInputs() {
    setState(() {});
  }

  // MODIFIED: This method now returns a List of Maps, where each map contains
  // a 'day' key with the individual day string. This format is often expected
  // when iterating over selected items in a confirmation screen.
  List<Map<String, String>> _formatSelectedDaysForOutput() {
    if (_selectedDaysOfWeek.isEmpty) {
      return [];
    }
    final List<String> orderedDays = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    final List<String> sortedSelectedDays = orderedDays
        .where((day) => _selectedDaysOfWeek.contains(day))
        .toList();

    return sortedSelectedDays.map((day) => {'day': day}).toList();
  }


  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isSmallScreen = screenWidth < _smallScreenBreakpoint;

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
            _buildPickYourDaysSelection(isSmallScreen),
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
          isSmallScreen: isSmallScreen,
          onLocationIconTap: () async {
            final String? selectedAddress = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MapSscreen(),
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
          isSmallScreen: isSmallScreen,
          onLocationIconTap: () async {
            final String? selectedAddress = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const MapSscreen(),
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
    required bool isSmallScreen,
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

  Widget _buildPickYourDaysSelection(bool isSmallScreen) {
    final double titleFontSize = isSmallScreen ? 15 : 18;
    final double containerPadding = isSmallScreen ? 8 : 10;
    final double dayButtonFontSize = isSmallScreen ? 12 : 14;
    final double dayButtonHorizontalPadding = isSmallScreen ? 18 : 22;
    final double dayButtonVerticalPadding = isSmallScreen ? 8 : 10;
    final double borderRadius = isSmallScreen ? 20 : 24;

    final List<String> days = [
      'SUN',
      'MON',
      'TUE',
      'WED',
      'THU',
      'FRI',
      'SAT',
    ];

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
        SizedBox(height: isSmallScreen ? 8 : 10),
        Container(
          padding: EdgeInsets.symmetric(horizontal: containerPadding, vertical: containerPadding / 2),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.blue.shade100),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: days.map((day) {
                final bool isSelected = _selectedDaysOfWeek.contains(day);
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: isSmallScreen ? 3 : 4),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedDaysOfWeek.remove(day);
                        } else {
                          _selectedDaysOfWeek.add(day);
                        }
                        _validateInputs();
                      });
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: dayButtonHorizontalPadding,
                        vertical: dayButtonVerticalPadding,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Colors.white,
                        borderRadius: BorderRadius.circular(borderRadius),
                        boxShadow: isSelected
                            ? [
                          BoxShadow(
                            color: Colors.blue.shade200.withOpacity(0.5),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ]
                            : null,
                      ),
                      child: Text(
                        day,
                        style: TextStyle(
                          fontSize: dayButtonFontSize,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSetYourFixedTime(bool isSmallScreen) {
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
              child: _buildTimePickerCardSelection(
                title: 'Pick-Up Time',
                time: _pickUpTime,
                onTimeChanged: (newTime) {
                  setState(() => _pickUpTime = newTime);
                  _validateInputs();
                },
                isSmallScreen: isSmallScreen,
              ),
            ),
            SizedBox(width: cardSpacing),
            Expanded(
              child: _buildTimePickerCardSelection(
                title: 'Drop-Off Time',
                time: _dropOffTime,
                onTimeChanged: (newTime) {
                  setState(() => _dropOffTime = newTime);
                  _validateInputs();
                },
                isSmallScreen: isSmallScreen,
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

  Widget _buildTimePickerCardSelection({
    required String title,
    required TimeOfDay time,
    required Function(TimeOfDay) onTimeChanged,
    required bool isSmallScreen,
  }) {
    final double verticalPadding = isSmallScreen ? 10 : 12;
    final double horizontalPadding = isSmallScreen ? 10 : 12;
    final double borderRadius = isSmallScreen ? 15 : 18;
    final double titleFontSize = isSmallScreen ? 14 : 16;
    final double timeComponentFontSize = isSmallScreen ? 20 : 24;


    return GestureDetector(
      onTap: () async {
        TimeOfDay? pickedTime = await showDialog<TimeOfDay>(
          context: context,
          builder: (BuildContext context) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: _buildTimePickerDialog(time, onTimeChanged, isSmallScreen),
            );
          },
        );
        if (pickedTime != null && pickedTime != time) {
          onTimeChanged(pickedTime);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            vertical: verticalPadding, horizontal: horizontalPadding),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: Colors.blue.shade100),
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
            Text(
              time.format(context),
              style: TextStyle(
                fontSize: timeComponentFontSize,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePickerDialog(TimeOfDay initialTime, Function(TimeOfDay) onTimeChanged, bool isSmallScreen) {
    TimeOfDay tempTime = initialTime;

    final double dialogWidth = isSmallScreen ? MediaQuery.of(context).size.width * 0.8 : 400;
    final double dialogHeight = isSmallScreen ? 280 : 350;
    final double borderRadius = isSmallScreen ? 15 : 20;
    final double itemExtent = isSmallScreen ? 40 : 50;
    final double fontSize = isSmallScreen ? 22 : 28;
    final double ampmFontSize = isSmallScreen ? 16 : 20;
    final double buttonPadding = isSmallScreen ? 10 : 15;
    final double buttonFontSize = isSmallScreen ? 14 : 16;

    return Center(
      child: StatefulBuilder( // Use StatefulBuilder to manage dialog's internal state
        builder: (context, setDialogState) {
          return Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(borderRadius),
            child: Container(
              width: dialogWidth,
              height: dialogHeight,
              padding: EdgeInsets.all(isSmallScreen ? 15 : 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Select Time',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 18 : 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 15 : 20),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildTimeWheel(
                          values: List.generate(12, (index) => (index + 1).toString().padLeft(2, '0')),
                          initialValue: tempTime.hourOfPeriod -1,
                          onSelected: (index) {
                            int selectedHour = index + 1;
                            setDialogState(() {
                              tempTime = TimeOfDay(
                                hour: tempTime.period == DayPeriod.am
                                    ? (selectedHour == 12 ? 0 : selectedHour)
                                    : (selectedHour == 12 ? 12 : selectedHour + 12),
                                minute: tempTime.minute,
                              );
                            });
                          },
                          itemExtent: itemExtent,
                          fontSize: fontSize,
                          isSmallScreen: isSmallScreen,
                        ),
                        Text(':', style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.bold)),
                        _buildTimeWheel(
                          values: List.generate(60, (index) => index.toString().padLeft(2, '0')),
                          initialValue: tempTime.minute,
                          onSelected: (index) {
                            setDialogState(() {
                              tempTime = TimeOfDay(hour: tempTime.hour, minute: index);
                            });
                          },
                          itemExtent: itemExtent,
                          fontSize: fontSize,
                          isSmallScreen: isSmallScreen,
                        ),
                        SizedBox(width: isSmallScreen ? 8 : 10),
                        _buildTimeWheel(
                          values: ['AM', 'PM'],
                          initialValue: tempTime.period == DayPeriod.am ? 0 : 1,
                          onSelected: (index) {
                            setDialogState(() {
                              tempTime = TimeOfDay(
                                hour: tempTime.hour + (index == 0 && tempTime.hour >= 12 ? -12 : (index == 1 && tempTime.hour < 12 ? 12 : 0)),
                                minute: tempTime.minute,
                              );
                            });
                          },
                          itemExtent: itemExtent,
                          fontSize: ampmFontSize,
                          isSmallScreen: isSmallScreen,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 15 : 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: buttonPadding),
                        ),
                        child: Text('Cancel', style: TextStyle(fontSize: buttonFontSize, color: Colors.grey)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          onTimeChanged(tempTime);
                          Navigator.pop(context, tempTime);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 10),
                          ),
                          padding: EdgeInsets.symmetric(horizontal: buttonPadding),
                        ),
                        child: Text('Select', style: TextStyle(fontSize: buttonFontSize, color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeWheel({
    required List<String> values,
    required int initialValue,
    required Function(int) onSelected,
    required double itemExtent,
    required double fontSize,
    required bool isSmallScreen,
  }) {
    return SizedBox(
      width: itemExtent * 1.5,
      height: itemExtent * 3,
      child: ListWheelScrollView.useDelegate(
        controller: FixedExtentScrollController(initialItem: initialValue),
        itemExtent: itemExtent,
        perspective: 0.005,
        diameterRatio: 1.2,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: onSelected,
        childDelegate: ListWheelChildBuilderDelegate(
          builder: (context, index) {
            if (index < 0 || index >= values.length) {
              return null;
            }
            return Center(
              child: Text(
                values[index],
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            );
          },
          childCount: values.length,
        ),
      ),
    );
  }


  Widget _buildNoteSection(bool isSmallScreen) {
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
    final double horizontalPadding = isSmallScreen ? 40 : 50;
    final double verticalPadding = isSmallScreen ? 12 : 15;
    final double fontSize = isSmallScreen ? 16 : 18;
    final double borderRadius = isSmallScreen ? 12 : 15;

    return Center(
      child: ElevatedButton(
        onPressed: () {
          print('Next button tapped!');
          print('Selected Pick-Up Time: ${_pickUpTime.format(context)}');
          print('Selected Drop-Off Time: ${_dropOffTime.format(context)}');
          print('Selected Days of Week: $_selectedDaysOfWeek');

          if (widget.onNext != null) {
            widget.onNext!(
              pickUpAddress: _homeAddressController.text,
              dropOffAddress: _dropOffLocationController.text,
              pickUpTime: _pickUpTime.format(context),
              dropOffTime: _dropOffTime.format(context),
              selectedDaysPerWeek: _formatSelectedDaysForOutput(),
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