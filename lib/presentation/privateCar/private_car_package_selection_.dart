import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/constants.dart';
import '../../domain/models/package.dart';

class CarPackageService {
  final Dio _dio = Dio();


  Future<List<Package>> getPackages() async {
    final response = await _dio.get('${Constants.baseUrl}/packages');

    if (response.statusCode == 200) {
      final List data = response.data;
      return data.map((json) => Package.fromJson(json)).toList();
    } else {
      throw Exception('Failed to fetch packages');
    }
  }
}


final carPackageServiceProvider = Provider<CarPackageService>((ref) => CarPackageService());

final carPackagesProvider = FutureProvider<List<Package>>((ref) async {
  final service = ref.read(carPackageServiceProvider);
  return service.getPackages();
});

// Track selected package
final selectedPackageProvider = StateProvider<Package?>((ref) => null);




class PrivateCarPackageScreen extends ConsumerWidget {
  const PrivateCarPackageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packagesAsync = ref.watch(carPackagesProvider);
    final selectedPackage = ref.watch(selectedPackageProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Select a Private Car Package')),
      body: packagesAsync.when(
        data: (packages) => ListView.builder(
          itemCount: packages.length,
          itemBuilder: (context, index) {
            final pkg = packages[index];
            final isSelected = selectedPackage?.id == pkg.id;

            return Card(
              color: isSelected ? Colors.blue.shade50 : null,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                title: Text(pkg.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Pickup: ${pkg.pickupLocation} at ${pkg.pickupTime}'),
                    Text('Drop-off: ${pkg.dropoffLocation} at ${pkg.dropoffTime}'),
                    Text('Price: \$${pkg.price.toStringAsFixed(2)}'),
                  ],
                ),
                trailing: isSelected ? const Icon(Icons.check_circle, color: Colors.blue) : null,
                onTap: () {
                  ref.read(selectedPackageProvider.notifier).state = pkg;
                },
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: selectedPackage == null
              ? null
              : () {
            // Proceed with selected package
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${selectedPackage.name} selected')),
            );
          },
          child: const Text('Confirm Package Selection'),
        ),
      ),
    );
  }
}
