import 'dart:io' show File;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:memorymap_project/db/note_db.dart';

class AddUpdateNotePage extends StatefulWidget {
  final Map<String, dynamic>? note;
  const AddUpdateNotePage({super.key, this.note});

  @override
  State<AddUpdateNotePage> createState() => _AddUpdateNotePageState();
}

class _AddUpdateNotePageState extends State<AddUpdateNotePage> {
  final JournalService journalService = JournalService();
  late TextEditingController titleController;
  late TextEditingController contentController;

  XFile? pickedFile; // works both on mobile & web
  Uint8List? webImageBytes; // for web
  String? existingImageUrl;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.note?['title']);
    contentController = TextEditingController(text: widget.note?['content']);
    existingImageUrl = widget.note?['image_url'];
  }

  // ===== Image picker function =====
  Future<void> pickImage() async {
    final picker = ImagePicker();
    try {
      final file = await picker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        if (kIsWeb) {
          // Web → read as bytes
          final bytes = await file.readAsBytes();
          setState(() {
            pickedFile = file;
            webImageBytes = bytes;
            existingImageUrl = null; // clear old image
          });
        } else {
          // Mobile/Desktop → use file path
          setState(() {
            pickedFile = file;
            existingImageUrl = null;
          });
        }
        print('Picked image path: ${file.path}');
      } else {
        print('No image selected.');
      }
    } catch (e) {
      print('Image picker error: $e');
    }
  }

  // ===== Save note function =====
  void saveNote() async {
    final title = titleController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty || content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title & content cannot be empty')),
      );
      return;
    }

    setState(() => isLoading = true);
    String? imageUrl = existingImageUrl;

    if (pickedFile != null) {
      if (kIsWeb && webImageBytes != null) {
        // Upload bytes for web
        imageUrl = await journalService.uploadImageWeb(
          webImageBytes!,
          pickedFile!.name,
        );
      } else {
        // Upload File for mobile
        imageUrl = await journalService.uploadImage(File(pickedFile!.path));
      }
    }

    try {
      if (widget.note == null) {
        await journalService.addNote(title, content, imageUrl: imageUrl);
      } else {
        await journalService.updateNote(
          widget.note!['id'],
          title,
          content,
          imageUrl: imageUrl,
        );
      }
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUpdate = widget.note != null;

    // ===== Image preview widget =====
    Widget imageWidget;
    if (pickedFile != null) {
      if (kIsWeb && webImageBytes != null) {
        imageWidget = Image.memory(webImageBytes!, fit: BoxFit.cover);
      } else {
        imageWidget = Image.file(File(pickedFile!.path), fit: BoxFit.cover);
      }
    } else if (existingImageUrl != null) {
      imageWidget = Image.network(existingImageUrl!, fit: BoxFit.cover);
    } else {
      imageWidget = const Center(child: Text('Tap to select an image 📷'));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F2F2),
      appBar: AppBar(
        title: Text(
          isUpdate ? 'Update Memory' : 'Create A Memory',
          style: GoogleFonts.nunito(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 12),
            child: Icon(Icons.bookmark, color: Colors.white),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              style: TextStyle(fontSize: 20),
              decoration: InputDecoration(
                hintText: "Enter title...",
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: contentController,
              style: TextStyle(fontSize: 20),
              maxLines: 6,
              decoration: InputDecoration(
                hintText: 'Start writing...',
                filled: true,
                fillColor: Colors.white,
                contentPadding: EdgeInsets.all(16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // ===== Image container =====
            GestureDetector(
              onTap: pickImage,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.hardEdge,
                child: imageWidget,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : saveNote,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isUpdate ? 'Update Memory' : 'Save Meomory'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
