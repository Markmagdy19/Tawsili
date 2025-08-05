import 'package:flutter/material.dart';
import 'package:flutter_tawkto/flutter_tawk.dart';


class CustomerServiceScreen extends StatelessWidget {
  const CustomerServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Tawk(directChatLink: 'https://tawk.to/chat/68259763d484f7190d619791/1ir9dene1',
      visitor: TawkVisitor(
        name: 'Shady ',
        email: 'Shady@gmail.com'
      ),

      ),
    );
  }
}
