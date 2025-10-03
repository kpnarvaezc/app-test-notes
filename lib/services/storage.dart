import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class StorageService {
  // Inicializar instancia de Firebase Storage
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Subir imagen y obtener URL
  Future<String> uploadImage(File file, String id) async {
    // Referencia del archivo dentro de Storage
    final aux = _storage.ref().child('notes_images/$id.jpg');
    // Subir el archivo
    try {
      await aux.putFile(file);
    } catch (e) {
      print('error: $e');
    }
    // Obtener URL pública para mostrar en la app
    return await aux.getDownloadURL();
  }
}
