import 'package:flutter/material.dart';
import '../resources/color_manager.dart';
import 'package:flutter/cupertino.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  // Initialize with today's date
  DateTime _selectedFromDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  DateTime _selectedToDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  String _selectedPeriod = 'Today'; // Default filter period
  String _selectedServiceType = 'Private Car'; // Default service type

  // Dummy service types for demonstration
  final List<String> _serviceTypes = [
    'Private Car',
    'University Bus',
    'School Bus',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // Go back to the previous screen
          },
        ),
        title: Row( // Wrap title and other elements in a Row
          children: [
            const SizedBox(width: 11), // Add SizedBox here
            Text(
              'Ride Logs History', // App bar title as per the image
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: const [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close the filter screen
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Cancel',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: ColorManager.black,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(width: 4), // Spacing between image and text
                      Image.asset(
                        'assets/images/png/x.png', // Path to your image
                        width: 20, // Adjust width as needed
                        height: 20, // Adjust height as needed
                        color: ColorManager.black, // Optional: Apply color tint
                      )
                    ],
                  ),
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter By :',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                    fontSize: 14,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Reset all filters
                    setState(() {
                      // Reset to current date only (midnight)
                      _selectedFromDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
                      _selectedToDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
                      _selectedPeriod = 'Today';
                      _selectedServiceType = 'Private Car'; // Reset to default
                    });
                  },
                  child: Text(
                    'Reset All',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ColorManager.blue, // Assuming blue is your primary color
                      fontFamily: 'Poppins',
                      decoration: TextDecoration.underline, // Add underline here
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            _buildSectionTitle('Date Range'),
            const SizedBox(height: 8.0),

            // Directly embed the CupertinoDatePicker for "From"
            buildCupertinoDatePickerSection(
              title: 'From',
              selectedDate: _selectedFromDate,
              onDateChanged: (date) {
                setState(() {
                  _selectedFromDate = date;
                });
              },
            ),
            const SizedBox(height: 16.0), // Spacing between the two date pickers

            // Directly embed the CupertinoDatePicker for "To"
            buildCupertinoDatePickerSection(
              title: 'To',
              selectedDate: _selectedToDate,
              onDateChanged: (date) {
                setState(() {
                  _selectedToDate = date;
                });
              },
            ),

            const SizedBox(height: 24.0),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPeriodButton('Today'),
                _buildPeriodButton('This Week'),
                _buildPeriodButton('This Month'),
              ],
            ),
            const SizedBox(height: 20.0),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            const SizedBox(height: 28.0),
            _buildServiceTypeSelection(),
            const SizedBox(height: 28.0),
            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context, {
                    'fromDate': _selectedFromDate.toIso8601String(),
                    'toDate': _selectedToDate.toIso8601String(),
                    'period': _selectedPeriod,
                    'serviceType': _selectedServiceType,
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.blue, // Use your primary button color
                  padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                child: Text(
                  'Apply Filter',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        fontFamily: 'Poppins',
        color: Colors.black87,
        fontSize: 16,
      ),
    );
  }

  // New widget to build the Cupertino Date Picker section
  Widget buildCupertinoDatePickerSection({
    required String title,
    required DateTime selectedDate,
    required Function(DateTime) onDateChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: ColorManager.blue,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 4.0),
        SizedBox( // Use SizedBox to give the date picker a fixed height
          height: 180, // Adjust height as needed to fit the content
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            onDateTimeChanged: onDateChanged,
            initialDateTime: selectedDate,
            minimumDate: DateTime(2000),
            maximumDate: DateTime(2101),

            backgroundColor: Colors.white,

          ),
        ),
      ],
    );
  }

  Widget _buildPeriodButton(String period) {
    bool isSelected = _selectedPeriod == period;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = period;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? ColorManager.darkGray : Colors.white,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: Colors.black),
        ),
        child: Text(
          period,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isSelected ? Colors.white : Colors.black87,
            fontFamily: 'Poppins',
          ),
        ),
      ),
    );
  }

  Widget _buildServiceTypeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8.0),
        SingleChildScrollView( // Make the row scrollable
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _serviceTypes.map((type) {
              bool isSelected = _selectedServiceType == type;
              return Padding(
                padding: const EdgeInsets.only(right: 10.0),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedServiceType = type;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? ColorManager.darkGray : Colors.white,
                      borderRadius: BorderRadius.circular(10.0),
                      border: Border.all(color: Colors.black),
                    ),
                    child: Text(
                      type,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}