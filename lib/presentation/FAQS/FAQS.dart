import 'package:flutter/material.dart';
import '../resources/color_manager.dart';
import '../resources/routes_manager.dart'; // Assuming this defines Routes.FAQSDetailsRoute
import 'FAQS-Details-screen.dart'; // Import the details screen

class FAQSScreen extends StatelessWidget {
  const FAQSScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('FAQS',style: TextStyle(fontSize: 25,fontWeight: FontWeight.w600,fontFamily: 'Poppins'),),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Type your question',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search,color: Colors.blue),
                  onPressed: () {
                    // Handle search icon tap
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18.0),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white ,
                contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: 2, // Example: Using 2 items based on your JSON example
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: Colors.white,
              ),
              itemBuilder: (context, index) {
                // In a real app, you would fetch actual FAQ data here
                // and pass the correct FAQ ID to FAQSListItem.
                // For demonstration, let's hardcode IDs.
                final int faqId = index == 0 ? 1 : 2; // Pass ID 1 for first, 2 for second
                final String questionText = index == 0
                    ? 'Title'
                    : 'Lorem Ipsum Dolor Sit Amet, consectetur um Dolor Sit ?';
                return FAQSListItem(faqId: faqId, questionText: questionText);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class FAQSListItem extends StatelessWidget {
  final int faqId;
  final String questionText;

  const FAQSListItem({super.key, required this.faqId, required this.questionText});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Navigate to FAQDetailsScreen, passing the faqId
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FAQDetailsScreen(faqId: faqId),
          ),
        );
        debugPrint('Item tapped! FAQ ID: $faqId');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child:  Row(
          children: [
            Expanded(
              child: Text(
                questionText, // Display the actual question text
                style: TextStyle(
                  fontSize: 14.0,
                  color: ColorManager.blue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16.0,
              color: Colors.black54,
            ),
          ],
        ),
      ),
    );
  }
}