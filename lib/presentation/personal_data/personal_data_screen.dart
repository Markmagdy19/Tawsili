import 'package:flutter/material.dart';

class PersonalDataScreen extends StatelessWidget {
  const PersonalDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return  Scaffold(
      appBar: AppBar(
        title: Text('Custom Bottom Navigation Bar'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
