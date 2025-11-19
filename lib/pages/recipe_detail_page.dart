import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RecipeDetailPage extends StatelessWidget {
  final String recipeId;

  RecipeDetailPage({required this.recipeId}); // no const

  @override
  Widget build(BuildContext context) {
    final docRef =
    FirebaseFirestore.instance.collection('recipes').doc(recipeId);

    return Scaffold(
      appBar: AppBar(
        title: Text('Recipe Details'),
        backgroundColor: Colors.deepOrangeAccent,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: docRef.get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Recipe not found'));
          }

          final recipe = snapshot.data!;
          final imageUrl = recipe['imageUrl'] as String?;

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(imageUrl, height: 200, fit: BoxFit.cover)
                    : Container(
                  height: 200,
                  color: Colors.orange[100],
                  child: Icon(Icons.fastfood,
                      size: 60, color: Colors.white70),
                ),
                SizedBox(height: 16),
                Text(
                  recipe['title'] ?? '',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  recipe['category'] ?? '',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
                SizedBox(height: 16),
                Text(
                  recipe['description'] ?? '',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 16),
                Text(
                  'Ingredients',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(recipe['ingredients'] ?? '', style: TextStyle(fontSize: 16)),
                SizedBox(height: 16),
                Text(
                  'Steps',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(recipe['steps'] ?? '', style: TextStyle(fontSize: 16)),
              ],
            ),
          );
        },
      ),
    );
  }
}
