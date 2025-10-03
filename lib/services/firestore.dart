import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:notes/models/note_model.dart';

class FireService extends GetxService {
  late final CollectionReference<Map<String, dynamic>> _collection;

  // Inicializar la colección de Firestore
  Future<FireService> init() async {
    _collection = FirebaseFirestore.instance.collection("notes");
    return this;
  }

  // Obtener todas las notas de Firebase
  Future<List<Note>> getAll() async {
    final qs = await _collection.orderBy('createdAt', descending: true).get();
    return qs.docs.map((d) {
      final m = d.data();
      m['id'] = d.id;
      return Note.fromJson(m);
    }).toList();
  }

  // Insertar una nota
  Future<Note> insert(Note t) async {
    final data = t.toJson();
    data['createdAt'] = FieldValue.serverTimestamp();
    final aux = await _collection.add(data);
    return t.copyWith(id: aux.id);
  }

  // Elimina una nota por su ID
  Future<void> deleteNote(String id) async {
    if (id.isEmpty) throw Exception("Id empty");

    await _collection.doc(id).delete();
  }
}
