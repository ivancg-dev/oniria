import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../theme/app_colors.dart';

class EntryFormScreen extends StatefulWidget {
  final dynamic entry;

  const EntryFormScreen({
    super.key,
    this.entry,
  });

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final titleController = TextEditingController();
  final textController = TextEditingController();
  final tagsController = TextEditingController();

  File? selectedImage;
  String? currentImageUrl;

  int selectedGenreId = 1;

  bool get isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      titleController.text = widget.entry['title'] ?? '';
      textController.text = widget.entry['text'] ?? '';
      currentImageUrl = widget.entry['imageUrl'];

      final genre = widget.entry['genre'];
      if (genre != null) {
        selectedGenreId = genre['id'] ?? 1;
      }

      final tags = widget.entry['tags'] ?? [];
      tagsController.text = tags
          .map((tag) => tag['name'])
          .where((name) => name != null)
          .join(', ');
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (image == null) {
      return;
    }

    setState(() {
      selectedImage = File(image.path);
    });
  }

  Future<void> saveEntry() async {
    final userId = await SessionService.getUserId();

    if (userId == null) {
      return;
    }

    String? imageUrl = currentImageUrl;

    if (selectedImage != null) {
      imageUrl = await ApiService.uploadImage(selectedImage!.path);
    }

    final tags = tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final success = isEditing
        ? await ApiService.updateEntry(
      entryId: widget.entry['id'],
      title: titleController.text,
      text: textController.text,
      genreId: selectedGenreId,
      tags: tags,
      imageUrl: imageUrl,
    )
        : await ApiService.createEntry(
      title: titleController.text,
      text: textController.text,
      userId: userId,
      genreId: selectedGenreId,
      tags: tags,
      imageUrl: imageUrl,
    );

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? isEditing
              ? 'Entry updated'
              : 'Entry saved'
              : 'Error saving entry',
        ),
      ),
    );

    if (success) {
      Navigator.pop(context, true);
    }
  }

  Widget buildImagePicker() {
    return GestureDetector(
      onTap: pickImage,
      child: Container(
        height: 170,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.gold.withOpacity(0.15),
          ),
        ),
        child: selectedImage != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.file(
            selectedImage!,
            fit: BoxFit.cover,
          ),
        )
            : currentImageUrl != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Image.network(
            'http://10.0.2.2:8089$currentImageUrl',
            fit: BoxFit.cover,
          ),
        )
            : const Center(
          child: Icon(
            Icons.image_outlined,
            size: 48,
            color: AppColors.gold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Entry' : 'New Entry'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.gold,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Column(
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                ),
              ),
              const SizedBox(height: 18),
              DropdownButtonFormField<int>(
                value: selectedGenreId,
                dropdownColor: AppColors.card,
                decoration: const InputDecoration(
                  labelText: 'Genre',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 1,
                    child: Text('Poetry'),
                  ),
                  DropdownMenuItem(
                    value: 2,
                    child: Text('Tale'),
                  ),
                  DropdownMenuItem(
                    value: 3,
                    child: Text('Thought'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedGenreId = value!;
                  });
                },
              ),
              const SizedBox(height: 18),
              TextField(
                controller: tagsController,
                decoration: const InputDecoration(
                  labelText: 'Tags (comma separated)',
                ),
              ),
              const SizedBox(height: 18),
              buildImagePicker(),
              const SizedBox(height: 18),
              Expanded(
                child: TextField(
                  controller: textController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    labelText: 'Write your dream...',
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveEntry,
                  child: Text(isEditing ? 'Update' : 'Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}