import 'package:flutter/material.dart';
import '../resources/color_manager.dart'; // Assuming ColorManager is defined here
import 'package:intl/intl.dart'; // For date formatting

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  DateTime? _selectedFromDate;
  DateTime? _selectedToDate;
  String _selectedPeriod = 'Today';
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
        title: Text(
          'Ride Logs History', // App bar title as per the image
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              // Reset all filters
              setState(() {
                _selectedFromDate = null;
                _selectedToDate = null;
                _selectedPeriod = 'Today';
                _selectedServiceType = 'Private Car'; // Reset to default
              });
            },
            child: Text(
              'Reset All',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: ColorManager.blue, // Assuming blue is your primary color
                fontFamily: 'Poppins',
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              Navigator.pop(context); // Close the filter screen
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter By :',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
            const SizedBox(height: 16.0),
            _buildSectionTitle('Date Range'),
            const SizedBox(height: 8.0),
            _buildDatePickerField(
              context,
              title: 'From',
              selectedDate: _selectedFromDate,
              onDateSelected: (date) {
                setState(() {
                  _selectedFromDate = date;
                });
              },
            ),
            const SizedBox(height: 16.0),
            _buildDatePickerField(
              context,
              title: 'To',
              selectedDate: _selectedToDate,
              onDateSelected: (date) {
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
            const SizedBox(height: 24.0),

            const Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),

            _buildServiceTypeSelection(),
            const SizedBox(height: 32.0),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  // Apply filters and pass them back to the previous screen
                  Navigator.pop(context, {
                    'fromDate': _selectedFromDate?.toIso8601String(),
                    'toDate': _selectedToDate?.toIso8601String(),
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
        fontWeight: FontWeight.bold,
        fontFamily: 'Poppins',
        color: Colors.black87,
      ),
    );
  }

  Widget _buildDatePickerField(
      BuildContext context, {
        required String title,
        required DateTime? selectedDate,
        required Function(DateTime) onDateSelected,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
            fontFamily: 'Poppins',
          ),
        ),
        const SizedBox(height: 4.0),
        GestureDetector(
          onTap: () async {
            DateTime? pickedDate = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2101),
              builder: (context, child) {
                return Theme(
                  data: ThemeData.light().copyWith(
                    colorScheme: ColorScheme.light(
                      primary: ColorManager.blue, // Header background color
                      onPrimary: Colors.white, // Header text color
                      surface: Colors.white, // Body background color
                      onSurface: Colors.black, // Body text color
                    ),
                    textButtonTheme: TextButtonThemeData(
                      style: TextButton.styleFrom(
                        foregroundColor: ColorManager.blue, // Button text color
                      ),
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (pickedDate != null) {
              onDateSelected(pickedDate);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedDate == null
                      ? 'Select Date'
                      : DateFormat('MMMM d, yyyy').format(selectedDate),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: selectedDate == null ? Colors.grey[700] : Colors.black87,
                    fontFamily: 'Poppins',
                  ),
                ),
                const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
              ],
            ),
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
          color: isSelected ? Colors.black : Colors.grey[200],
          borderRadius: BorderRadius.circular(10.0),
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
        _buildSectionTitle('Service Type'), // Title for service type selection
        const SizedBox(height: 8.0),
        Wrap(
          spacing: 10.0,
          runSpacing: 10.0,
          children: _serviceTypes.map((type) {
            bool isSelected = _selectedServiceType == type;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedServiceType = type;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.black : Colors.grey[200],
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Text(
                  type,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
