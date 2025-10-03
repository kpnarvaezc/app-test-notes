import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:notes/controllers/note_controller.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class NoteAddView extends GetView<NoteController> {
  const NoteAddView({super.key});

  @override
  Widget build(BuildContext context) {
    // Controlador para el título de la nota
    final titleCtrl = TextEditingController();

    // Estado observable para el "mood"
    final mood = ''.obs;

    // Tipos de estados de ánimo disponibles
    final moodTypes = [
      'mood_happy'.tr,
      'mood_sad'.tr,
      'mood_angry'.tr,
      'mood_worried'.tr,
    ];

    // Imagen seleccionada (puede ser null al inicio)
    final pickedImage = Rx<File?>(null);

    return Scaffold(
      appBar: AppBar(title: Text('new_note'.tr)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Botón para tomar foto con la cámara
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  final picker = ImagePicker();
                  final file = await picker.pickImage(
                    source: ImageSource.camera,
                  );
                  if (file != null) pickedImage.value = File(file.path);
                } catch (e) {
                  Get.snackbar(
                    'photo_error'.tr,
                    e.toString(),
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              },
              icon: const Icon(Icons.camera_alt),
              label: Text('photo_take'.tr),
            ),

            const SizedBox(height: 12),
            // Vista previa de la imagen seleccionada
            Obx(() {
              if (pickedImage.value != null) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.file(
                    pickedImage.value!,
                    fit: BoxFit.cover,
                    height: 50,
                  ),
                );
              } else {
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  height: 200,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[200],
                  ),
                  child: Text(
                    'photo_empty'.tr, // Texto de "sin foto"
                    style: const TextStyle(color: Colors.black54),
                  ),
                );
              }
            }),

            // Seleccionar estado de ánimo
            Obx(
              () => DropdownButtonFormField<String>(
                initialValue: mood.value.isEmpty ? null : mood.value,
                items: moodTypes
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (val) => mood.value = val ?? '',
                decoration: InputDecoration(
                  labelText: 'mood_label'.tr,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Campo para ingresar el título de la nota
            TextField(
              controller: titleCtrl,
              maxLines: 5, // permite varias líneas, se adapta como textarea
              minLines: 3, // altura mínima
              decoration: InputDecoration(
                labelText: 'note_label'.tr,
                alignLabelWithHint:
                    true, // alinea el label arriba cuando hay varias líneas
                border: const OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // Botón para guardar la nota
            ElevatedButton.icon(
              onPressed: () async {
                final title = titleCtrl.text.trim();

                // Validación: título y mood no deben estar vacíos
                if (title.isEmpty || mood.value.isEmpty) {
                  Get.snackbar(
                    'form_invalid'.tr,
                    'fill_fields'.tr,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                  return;
                }

                try {
                  // Guardar nota en el controlador (con foto opcional)
                  await controller.insert(title, mood.value);
                  Get.back(); // Regresar a la lista
                  Get.snackbar(
                    'save_success'.tr,
                    'note_saved'.tr,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                } catch (e) {
                  Get.snackbar(
                    'Error',
                    e.toString(),
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              },
              icon: const Icon(Icons.save),
              label: Text('save'.tr),
            ),
          ],
        ),
      ),
    );
  }
}
