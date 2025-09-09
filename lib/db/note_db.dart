import 'dart:io' show File;
import 'dart:typed_data';
import 'package:memorymap_project/auth/auth_services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class JournalService {
  final SupabaseClient supabase = Supabase.instance.client;
  final AuthService authService = AuthService();

  // ===== Add note =====
  Future<void> addNote(String title, String content, {String? imageUrl}) async {
    final uid = authService.getCurrentUserUid();
    if (uid == null) return;

    await supabase.from('Journal').insert({
      'uid': uid,
      'title': title,
      'content': content,
      'image_url': imageUrl,
    });
  }

  // ===== Update note =====
  Future<void> updateNote(
    int id,
    String title,
    String content, {
    String? imageUrl,
  }) async {
    final uid = authService.getCurrentUserUid();
    if (uid == null) return;

    await supabase
        .from('Journal')
        .update({
          'title': title,
          'content': content,
          'image_url': imageUrl,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id)
        .eq('uid', uid);
  }

  // ===== Delete note =====
  Future<void> deleteNote(int id) async {
    final uid = authService.getCurrentUserUid();
    if (uid == null) return;

    await supabase.from('Journal').delete().eq('id', id).eq('uid', uid);
  }

  // ===== Get all notes =====
  Future<List<Map<String, dynamic>>> getNotes() async {
    final uid = authService.getCurrentUserUid();
    if (uid == null) return [];

    final response = await supabase
        .from('Journal')
        .select('id, title, content, image_url, created_at, updated_at')
        .eq('uid', uid)
        .order('id');
    return List<Map<String, dynamic>>.from(response);
  }

  // ===== Upload image (MOBILE / DESKTOP) =====
  Future<String?> uploadImage(File file) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
      await supabase.storage.from('journal-images').upload(fileName, file);
      return supabase.storage.from('journal-images').getPublicUrl(fileName);
    } catch (e) {
      print("Upload error (mobile): $e");
      return null;
    }
  }

  // ===== Upload image (WEB) =====
  Future<String?> uploadImageWeb(Uint8List bytes, String fileName) async {
    try {
      final filePath = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await supabase.storage
          .from('journal-images')
          .uploadBinary(filePath, bytes);
      return supabase.storage.from('journal-images').getPublicUrl(filePath);
    } catch (e) {
      print("Upload error (web): $e");
      return null;
    }
  }
}
