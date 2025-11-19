import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateRecipePage extends StatefulWidget {
  const CreateRecipePage({super.key});

  @override
  State<CreateRecipePage> createState() => _CreateRecipePageState();
}

class _CreateRecipePageState extends State<CreateRecipePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _stepsController = TextEditingController();

  File? _imageFile;
  Uint8List? _webImageData;
  final picker = ImagePicker();
  bool _isLoading = false;

  // Pick image (works Web & Mobile)
  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(
        source: ImageSource.gallery, maxWidth: 800, maxHeight: 800, imageQuality: 50);
    if (pickedFile != null) {
      if (kIsWeb) {
        _webImageData = await pickedFile.readAsBytes();
      } else {
        _imageFile = File(pickedFile.path);
      }
      setState(() {});
    }
  }

  // Upload image to Supabase Storage
  Future<String?> _uploadImageToSupabase() async {
    if (!Supabase.instance.isInitialized) {
      print("Supabase not initialized!");
      return null;
    }

    try {
      String fileName = DateTime.now().millisecondsSinceEpoch.toString() + ".jpg";
      Uint8List imageData;

      if (kIsWeb && _webImageData != null) {
        imageData = _webImageData!;
      } else if (_imageFile != null) {
        imageData = await _imageFile!.readAsBytes();
      } else {
        return null;
      }

      await Supabase.instance.client.storage
          .from('recipe_images')
          .uploadBinary(fileName, imageData, fileOptions: const FileOptions(contentType: 'image/jpeg'));

      final url = Supabase.instance.client.storage
          .from('recipe_images')
          .getPublicUrl(fileName);

      return url;
    } catch (e) {
      print('Supabase upload error: $e');
      return null;
    }
  }

  // Save recipe in Firestore
  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    // Upload image first
    String? imageUrl = await _uploadImageToSupabase();

    // Save recipe data in Firestore
    await FirebaseFirestore.instance.collection('recipes').add({
      'title': _titleController.text.trim(),
      'category': _categoryController.text.trim(),
      'description': _descriptionController.text.trim(),
      'ingredients': _ingredientsController.text.trim(),
      'steps': _stepsController.text.trim(),
      'imageUrl': imageUrl ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Recipe added!')),
    );

    // Clear form
    _titleController.clear();
    _categoryController.clear();
    _descriptionController.clear();
    _ingredientsController.clear();
    _stepsController.clear();
    _imageFile = null;
    _webImageData = null;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Recipe')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  color: Colors.grey[300],
                  child: kIsWeb
                      ? (_webImageData != null
                      ? Image.memory(_webImageData!, fit: BoxFit.cover)
                      : const Icon(Icons.add_a_photo, size: 50))
                      : (_imageFile != null
                      ? Image.file(_imageFile!, fit: BoxFit.cover)
                      : const Icon(Icons.add_a_photo, size: 50)),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => v!.isEmpty ? 'Enter title' : null,
              ),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
                validator: (v) => v!.isEmpty ? 'Enter category' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (v) => v!.isEmpty ? 'Enter description' : null,
              ),
              TextFormField(
                controller: _ingredientsController,
                decoration: const InputDecoration(labelText: 'Ingredients'),
                validator: (v) => v!.isEmpty ? 'Enter ingredients' : null,
              ),
              TextFormField(
                controller: _stepsController,
                decoration: const InputDecoration(labelText: 'Steps'),
                validator: (v) => v!.isEmpty ? 'Enter steps' : null,
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: _saveRecipe,
                child: const Text('Save Recipe'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
