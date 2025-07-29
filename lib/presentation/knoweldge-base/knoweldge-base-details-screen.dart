// knoweldge-base-details-screen.dart
import 'package:flutter/material.dart';
import '../../domain/models/knoweldge-base/knoweldge-base-details.dart';
import 'API-service.dart';

class KnowledgeBaseDetailsScreen extends StatefulWidget {
  final int articleId; // Add this line to accept the ID

  const KnowledgeBaseDetailsScreen({super.key, required this.articleId}); // Modify the constructor

  @override
  State<KnowledgeBaseDetailsScreen> createState() => _KnowledgeBaseDetailsScreenState();
}

class _KnowledgeBaseDetailsScreenState extends State<KnowledgeBaseDetailsScreen> {
  late Future<KnowledgeBaseDetail> _articleFuture;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _articleFuture = _apiService.fetchKnowledgeBaseArticle(widget.articleId); // Use widget.articleId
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
        title: const Text('', style: TextStyle(fontSize: 20,fontWeight: FontWeight.w600,fontFamily: 'Poppins')),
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
                  Text(
                    article.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Container(
                      width: 348,
                      height: 365,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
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
                        child: Icon(Icons.image, size: 50, color: Colors.blueGrey),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    firstSentence + '.',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    restOfDescription,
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