import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:notes/controllers/lang_controller.dart';
import 'package:notes/controllers/note_controller.dart';
import 'package:notes/views/note_add.dart';
import 'dart:convert';

// Vista principal que muestra la lista de notas
// Extiende de GetView para acceder al controlador NoteController
class NoteListView extends GetView<NoteController> {
  const NoteListView({super.key});

  @override
  Widget build(BuildContext context) {
    // Se obtiene el controlador de idioma
    final lang = Get.find<LangController>();

    return Scaffold(
      appBar: AppBar(
        title: Text('title'.tr), // título traducido
        actions: [
          // Botón para refrescar la lista desde Firestore
          IconButton(onPressed: controller.load, icon: Icon(Icons.refresh)),

          // Botón para alternar entre tema claro y oscuro
          IconButton(
            onPressed: () => Get.changeThemeMode(
              Get.isDarkMode ? ThemeMode.light : ThemeMode.dark,
            ),
            icon: Icon(Get.isDarkMode ? Icons.light_mode : Icons.dark_mode),
          ),

          // Botón para mostrar opciones de idioma
          IconButton(onPressed: lang.showLanguage, icon: Icon(Icons.translate)),
        ],
      ),
      body: Column(
        children: [
          // Botón para navegar a la pantalla de agregar nota
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: ElevatedButton.icon(
              onPressed: () {
                Get.to(const NoteAddView());
              },
              icon: const Icon(Icons.add),
              label: Text('add'.tr),
            ),
          ),

          // Lista de notas usando programación reactiva con Obx
          Expanded(
            child: Obx(() {
              // Mostrar loader mientras carga
              if (controller.loading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              // Mostrar mensaje si no hay notas
              if (controller.notes.isEmpty) {
                return Center(child: Text('no_note'.tr));
              }

              // Construir lista de notas
              return ListView.builder(
                itemCount: controller.notes.length,
                itemBuilder: (_, i) {
                  final note = controller.notes[i];

                  // Widget que permite deslizar para eliminar (Dismissible)
                  return Dismissible(
                    key: ValueKey('note-${note.id}'),

                    // Fondo rojo con ícono de borrar al deslizar
                    background: Container(
                      color: Colors.redAccent,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),

                    direction: DismissDirection
                        .endToStart, // deslizar de derecha a izquierda
                    // Confirmación antes de eliminar
                    confirmDismiss: (_) async {
                      final ok =
                          await Get.dialog<bool>(
                            AlertDialog(
                              title: Text('confirm_delete'.tr),
                              content: Text('description'.tr),
                              actions: [
                                TextButton(
                                  onPressed: () => Get.back(result: false),
                                  child: Text('cancel'.tr),
                                ),
                                ElevatedButton(
                                  onPressed: () => Get.back(result: true),
                                  child: Text('accept'.tr),
                                ),
                              ],
                            ),
                          ) ??
                          false;

                      // Si el usuario confirma, se elimina la nota
                      if (ok) {
                        controller.deleteNote(i);
                        Get.snackbar(
                          'delete_success'.tr,
                          'note_deleted'.tr,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      }
                      return ok;
                    },

                    // Cada elemento de la lista es una nota
                    child: ListTile(
                      // Imagen en miniatura o ícono por defecto
                      leading: buildImageFromBase64(note.imageBase64),

                      // Título de la nota
                      title: Text(
                        note.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),

                      // Estado de ánimo guardado
                      subtitle: Text(note.mood),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  // Método auxiliar para construir la imagen a partir de Base64
  // Si no hay imagen o falla la conversión, muestra un ícono
  Widget buildImageFromBase64(String? imageBase64) {
    if (imageBase64 == null) {
      return const Icon(Icons.note, size: 40); // ícono por defecto
    }
    try {
      final bytes = base64Decode(imageBase64);
      return Image.memory(
        bytes,
        width: 50,
        height: 50,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const Icon(Icons.broken_image, size: 40),
      );
    } catch (e) {
      return const Icon(Icons.broken_image, size: 40);
    }
  }
}
