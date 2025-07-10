import 'package:flutter/material.dart';
import '../../domain/models/knoweldge-base/knoweldge-base-details.dart'; // Assuming this path is correct
import 'API-service.dart'; // Import your ApiService

class KnowledgeBaseDetailsScreen extends StatefulWidget {
  const KnowledgeBaseDetailsScreen({super.key});

  @override
  State<KnowledgeBaseDetailsScreen> createState() => _KnowledgeBaseDetailsScreenState();
}

class _KnowledgeBaseDetailsScreenState extends State<KnowledgeBaseDetailsScreen> {
  late Future<KnowledgeBaseDetail> _articleFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    // For demonstration, use a hardcoded ID. In a real app, this would come from navigation.
    _articleFuture = _apiService.fetchKnowledgeBaseArticle(1);
  }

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
        // Remove the title from AppBar to match the image design
        title: const Text('', style: TextStyle(fontSize: 20,fontWeight: FontWeight.w600,fontFamily: 'Poppins')), // Set to empty string or remove
        centerTitle: false,
      ),
      body: FutureBuilder<KnowledgeBaseDetail>(
        future: _articleFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final article = snapshot.data!;

            // Split the description to achieve the bold first sentence
            // This is a simple approach; for more complex cases, consider rich text parsing.
            List<String> descriptionParts = article.description.split('. ');
            String firstSentence = '';
            String restOfDescription = '';

            if (descriptionParts.isNotEmpty) {
              firstSentence = descriptionParts[0];
              if (descriptionParts.length > 1) {
                restOfDescription = descriptionParts.sublist(1).join('. ');
              }
            }


            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title from the API response, styled as in the image
                  Text(
                    article.title, //
                    style: const TextStyle(
                      fontSize: 18, // Adjust font size to match the image
                      fontWeight: FontWeight.bold, // Keep bold for title
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Image placeholder as seen in the image
                  Center(
                    child: Container(
                      width: 348,
                      height: 365,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100, // Light blue background
                        borderRadius: BorderRadius.circular(8),
                      ),
                      // If you intend to show the image if available, keep the Image.network part.
                      // For a strict match to the screenshot (which is just a colored box),
                      // you might remove the Image.network conditional.
                      child: article.image != null && article.image!.isNotEmpty
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          article.image!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(child: Text('Image not available'));
                          },
                        ),
                      )
                          : const Center(
                        child: Icon(Icons.image, size: 50, color: Colors.blueGrey), // Placeholder icon
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // The initial part of the description, bolded
                  Text(
                    firstSentence + '.', // Display the first sentence
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600, // Make the first sentence bold
                    ),
                  ),
                  const SizedBox(height: 8), // Small space between bold and regular text
                  // The rest of the description
                  Text(
                    restOfDescription, // Display the rest of the description
                    style: const TextStyle(fontSize: 14,fontWeight: FontWeight.w300,fontFamily: 'Poppins'),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text('No data found.'));
          }
        },
      ),
    );
  }
}