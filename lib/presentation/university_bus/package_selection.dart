import 'package:flutter/material.dart';

import '../../domain/models/package.dart';

class PackageSelectionScreen extends StatefulWidget {
  const PackageSelectionScreen({super.key});

  @override
  State<PackageSelectionScreen> createState() => _PackageSelectionScreenState();
}

class _PackageSelectionScreenState extends State<PackageSelectionScreen> {
  Package? _selectedPackage;

  final List<Package> _packages = [
    Package(
      id: 1,
      name: 'Morning Commute',
      price: 250.00,
      pickupLocation: 'University Main Gate',
      dropoffLocation: 'Downtown Dorms',
      pickupTime: '07:30 AM',
      dropoffTime: '08:00 AM',
    ),
    Package(
      id: 2,
      name: 'Evening Return',
      price: 220.00,
      pickupLocation: 'Downtown Dorms',
      dropoffLocation: 'University Main Gate',
      pickupTime: '05:00 PM',
      dropoffTime: '05:30 PM',
    ),
    Package(
      id: 3,
      name: 'Full Day Campus',
      price: 450.00,
      pickupLocation: 'North Campus Residences',
      dropoffLocation: 'University Library',
      pickupTime: '08:45 AM',
      dropoffTime: '09:00 AM',
    ),
    Package(
      id: 4,
      name: 'Late Night Study',
      price: 180.00,
      pickupLocation: 'University Library',
      dropoffLocation: 'South Campus Apartments',
      pickupTime: '10:00 PM',
      dropoffTime: '10:15 PM',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Bus Package'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: _packages.isEmpty
          ? const Center(child: Text('No packages available at the moment.'))
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _packages.length,
        itemBuilder: (context, index) {
          final package = _packages[index];
          return PackageCard(
            package: package,
            isSelected: _selectedPackage?.id == package.id,
            onSelect: (selectedPackage) {
              setState(() {
                _selectedPackage = selectedPackage;
              });
            },
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _selectedPackage == null
              ? null // Disable button if no package is selected
              : () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('You selected: ${_selectedPackage!.name}'),
                duration: const Duration(seconds: 2),
              ),
            );
            // In a real app, you might pass _selectedPackage to a payment screen or confirm subscription
            // Example: Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentScreen(package: _selectedPackage!)));
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green, // Background color
            foregroundColor: Colors.white, // Text color
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            _selectedPackage == null
                ? 'Select a Package'
                : 'Subscribe to ${_selectedPackage!.name}',
            style: const TextStyle(fontSize: 18),
          ),
        ),
      ),
    );
  }
}

class PackageCard extends StatelessWidget {
  final Package package;
  final bool isSelected;
  final ValueChanged<Package> onSelect;

  const PackageCard({
    super.key,
    required this.package,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: isSelected ? 8 : 2, // Highlight selected card
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: isSelected
            ? const BorderSide(color: Colors.blueAccent, width: 3.0)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => onSelect(package),
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      package.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle, color: Colors.green, size: 30),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '\$${package.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepOrange,
                ),
              ),
              const SizedBox(height: 12),
              _buildInfoRow(Icons.location_on, 'Pickup:', package.pickupLocation),
              _buildInfoRow(Icons.access_time, 'Time:', package.pickupTime),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.location_on, 'Dropoff:', package.dropoffLocation),
              _buildInfoRow(Icons.access_time, 'Time:', package.dropoffTime),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 8),
          Text(
            '$label ',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }
}