import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/app/constants.dart';

import '../../domain/models/services.dart';
final Dio _dio = Dio();

final serviceListProvider = FutureProvider<List<Service>>((ref) async {
  final response = await _dio.get('${Constants.baseUrl}/Service');

  if (response.statusCode == 200) {
    final List data = response.data;
    return data.map((json) => Service.fromJson(json)).toList();
  } else {
    throw Exception('Failed to fetch Services');
  }
});














class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceAsyncValue = ref.watch(serviceListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Tawsili Services')),
      body: serviceAsyncValue.when(
        data: (services) => Padding(
          padding: const EdgeInsets.all(16.0),
          child: GridView.builder(
            itemCount: services.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemBuilder: (context, index) {
              final service = services[index];
              return ServiceCard(
                title: service.title,
                icon: Icons.directions_car, // Change this if using dynamic icons
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${service.title} tapped')),
                  );
                },
              );
            },
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.grey.shade200,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.blue),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}


