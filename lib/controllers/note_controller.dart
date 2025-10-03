import 'package:get/get.dart';
import 'package:notes/models/note_model.dart';
import 'package:notes/services/firestore.dart';
import 'package:notes/services/storage.dart';
import 'dart:io';
import 'dart:convert';

class NoteController extends GetxController {
  final notes = <Note>[].obs;
  final loading = false.obs;

  late final StorageService storageService;
  late final FireService fireService;

  @override
  void onInit() {
    super.onInit();
    storageService = Get.find<StorageService>();
    fireService = Get.find<FireService>();
    load();
  }

  // Cargar todas las notas de Firestore
  Future<void> load() async {
    loading.value = true;
    try {
      notes.value = await fireService.getAll();
    } catch (e) {
      _err(e);
    } finally {
      loading.value = false;
    }
  }

  // Insertar nota con foto y estado de ánimo
  Future<void> insert(String title, String mood, [File? imageFile]) async {
    try {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      String? imageBase64;

      // Convertir imagen a Base64
      if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        imageBase64 = base64Encode(bytes);
      }

      // Insertar la nota en Firestore
      final created = await fireService.insert(
        Note(id: id, title: title, mood: mood, imageBase64: imageBase64),
      );

      notes.insert(0, created);
    } catch (e) {
      _err(e);
    }
  }

  // Elimiar nota
  Future<void> deleteNote(int i) async {
    if (i < 0 || i >= notes.length) return;
    final note = notes.removeAt(i);
    try {
      await fireService.deleteNote(note.id.toString());
    } catch (e) {
      notes.insert(i, note);
      _err(e);
    }
  }

  // Manejar errores
  void _err(Object e) {
    Get.snackbar(
      'Error',
      e.toString(),
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
    );
  }
}
