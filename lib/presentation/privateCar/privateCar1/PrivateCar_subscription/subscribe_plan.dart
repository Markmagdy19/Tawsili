import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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

      formattedWeeks.add({
        'week': '${weekCounter}st Week', // You might need to adjust "st", "nd", "rd", "th"
        'days': daysSummary,
      });
      weekCounter++;
    }
    return formattedWeeks;
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height - (16 * 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPlanDetails(),
            const Divider(height: 30, thickness: 1, indent: 0, endIndent: 20),
            _buildDestinationSection(),
            const Divider(height: 30, thickness: 1, indent: 0, endIndent: 20),
            _buildPickYourDaysCalendar(),
            const Divider(height: 30, thickness: 1, indent: 0, endIndent: 20),
            _buildSetYourFixedTime(),
            const Divider(height: 30, thickness: 1, indent: 0, endIndent: 20),
            _buildNoteSection(),
            const Divider(height: 30, thickness: 1, indent: 0, endIndent: 20),
            if (_areAllFieldsValid()) _buildNextButton(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanDetails() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Monthly',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              SizedBox(width: 5),
              Text(
                'Subscription',
                style: TextStyle(fontSize: 14, color: Colors.black),
              ),
              SizedBox(height: 3),
              Text(
                'package price',
                style: TextStyle(fontSize: 14, color: Colors.black),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.radio_button_checked,
            color: Colors.blue,
            size: 23,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildDestinationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Destination',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        _buildDestinationInputField(
          controller: _homeAddressController,
          hintText: 'Enter Pick-up Location',
          readOnly: false,
          onLocationIconTap: () async {
            final String? selectedAddress = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationScreen(),
              ),
            );
            if (selectedAddress != null) {
              _homeAddressController.text = selectedAddress;
            }
          },
        ),
        const SizedBox(height: 15),
        _buildDestinationInputField(
          controller: _dropOffLocationController,
          hintText: 'Enter Drop-off Location',
          readOnly: false,
          onLocationIconTap: () async {
            final String? selectedAddress = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SearchLocationScreen(),
              ),
            );
            if (selectedAddress != null) {
              _dropOffLocationController.text = selectedAddress;
            }
          },
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildDestinationInputField({
    required TextEditingController controller,
    required String hintText,
    bool readOnly = false,
    String? initialValue,
    VoidCallback? onLocationIconTap,
  }) {
    if (initialValue != null && controller.text.isEmpty) {
      controller.text = initialValue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 3,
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
            icon: const Icon(Icons.location_on_outlined, color: Colors.grey),
            onPressed: onLocationIconTap,
          ),
        ),
        style: const TextStyle(fontSize: 14),
        cursorColor: Colors.blue,
      ),
    );
  }

  Widget _buildBulletText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.circle, size: 8, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPickYourDaysCalendar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pick Your Days',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              _buildMonthNavigation(),
              const SizedBox(height: 10),
              _buildDaysOfWeek(),
              const SizedBox(height: 10),
              _buildCalendarGrid(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthNavigation() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.grey),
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
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.arrow_forward_ios,
            size: 16,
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

  Widget _buildDaysOfWeek() {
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
          width: 32,
          child: Text(
            day,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isWeekend ? Colors.black : Colors.black,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarGrid() {
    final int daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final int firstDayOfWeek =
        DateTime(_displayedMonth.year, _displayedMonth.month, 1).weekday % 7;

    List<Widget> dayWidgets = [];

    for (int i = 0; i < firstDayOfWeek; i++) {
      dayWidgets.add(const SizedBox.shrink());
    }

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
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.blue.shade300
                  : (isToday ? Colors.blue.shade100 : Colors.transparent),
              borderRadius: BorderRadius.circular(8),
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
              ),
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.0,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: dayWidgets.length,
      itemBuilder: (context, index) => dayWidgets[index],
    );
  }

  @override
  Widget _buildSetYourFixedTime() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Set Your Fixed Time',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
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
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildTimePickerCard(
                title: 'Drop-Off Time',
                time: _dropOffTime,
                onTimeChanged: (newTime) {
                  setState(() => _dropOffTime = newTime);
                  _validateInputs();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildBulletText('Picked Pick-Up Time: ${_pickUpTime.format(context)}'),
        _buildBulletText(
          'Picked Drop-Off Time: ${_dropOffTime.format(context)}',
        ),
      ],
    );
  }

  Widget _buildTimePickerCard({
    required String title,
    required TimeOfDay time,
    required Function(TimeOfDay) onTimeChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(15.0),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100.withOpacity(0.5),
            offset: const Offset(4, 4),
            blurRadius: 10,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.5),
            offset: const Offset(-4, -4),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.blue.shade800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: _buildTimeUnitController(
                  value: time.hourOfPeriod.toString().padLeft(2, '0'),
                  onIncrement: () => _adjustTime(time, 'hour', 1, onTimeChanged),
                  onDecrement: () => _adjustTime(time, 'hour', -1, onTimeChanged),
                ),
              ),
              const Text(
                ':',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Expanded(
                child: _buildTimeUnitController(
                  value: time.minute.toString().padLeft(2, '0'),
                  onIncrement: () => _adjustTime(time, 'minute', 1, onTimeChanged),
                  onDecrement: () => _adjustTime(time, 'minute', -1, onTimeChanged),
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: _buildAmPmController(
                  value: time.period == DayPeriod.am ? 'AM' : 'PM',
                  onToggle: () => _adjustTime(time, 'period', 1, onTimeChanged),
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
  }) {
    return Column(
      children: [
        IconButton(
          icon: const Icon(
            Icons.keyboard_arrow_up,
            size: 20,
            color: Colors.blue,
          ),
          onPressed: onIncrement,
          splashRadius: 20,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          margin: const EdgeInsets.symmetric(vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 20,
            color: Colors.blue,
          ),
          onPressed: onDecrement,
          splashRadius: 20,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildAmPmController({
    required String value,
    required VoidCallback onToggle,
  }) {
    return Column(
      children: [
        IconButton(
          icon: const Icon(
            Icons.keyboard_arrow_up,
            size: 20,
            color: Colors.blue,
          ),
          onPressed: onToggle,
          splashRadius: 20,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        GestureDetector(
          onTap: onToggle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            margin: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 20,
            color: Colors.blue,
          ),
          onPressed: onToggle,
          splashRadius: 20,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  Widget _buildNoteSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(15.0),
        border: Border.all(color: Colors.blue.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade100.withOpacity(0.5),
            offset: const Offset(4, 4),
            blurRadius: 10,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.5),
            offset: const Offset(-4, -4),
            blurRadius: 10,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Note!',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'The Driver will only waits 15 minutes',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            softWrap: true,
          ),
        ],
      ),
    );
  }

  Widget _buildNextButton() {
    return Center(
      child: ElevatedButton(
        onPressed: () {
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
            borderRadius: BorderRadius.circular(15.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
        ),
        child: const Text(
          'Next',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}