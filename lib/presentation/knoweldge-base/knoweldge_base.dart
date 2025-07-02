import 'package:flutter/material.dart';

class KnowledgeBaseScreen extends StatelessWidget {
  const KnowledgeBaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Handle back button press
            Navigator.pop(context); // Example: Pop the current screen
          },
        ),
        title: const Text('Knowledge Base'),
        centerTitle: false, // Align title to the left as in the image
        elevation: 0, // No shadow for the app bar
        backgroundColor: Colors.white, // White background for the app bar
        foregroundColor: Colors.black, // Black text color for the app bar
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Type your question',
                prefixIcon: const Icon(Icons.search), // Search icon on the left
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    // Handle search icon tap (e.g., submit search)
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide.none, // No border line
                ),
                filled: true,
                fillColor: Colors.grey[200], // Light grey background for the text field
                contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: 10, // Example: 10 list items
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: Colors.grey, // Grey divider
              ),
              itemBuilder: (context, index) {
                return const KnowledgeBaseListItem();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class KnowledgeBaseListItem extends StatelessWidget {
  const KnowledgeBaseListItem({super.key});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Handle tapping on a knowledge base item
        debugPrint('Item tapped!');
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: const Row(
          children: [
            Expanded(
              child: Text(
                'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore.',
                style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.blue, // Blue text as in the image
                ),
              ),
            ),
            Icon(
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