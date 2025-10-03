import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:notes/controllers/lang_controller.dart';
import 'package:notes/controllers/note_controller.dart';
import 'package:notes/services/firestore.dart';
import 'package:notes/services/storage.dart';
import 'package:notes/views/note_list.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:notes/firebase_options.dart';
import 'package:notes/utils/app_translation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //Inicializar Servicios Firebase: Se hace aquí antes de cualquier servicio para que FireService pueda usar Firebase sin errores de "not initialized".
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Get.putAsync(() async => FireService().init());
  Get.put(StorageService(), permanent: true);
  // Controladores
  Get.put(NoteController());
  Get.put(LangController());
  //Ejecutar la aplicación
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = Get.find<LangController>();
    // Se usa Obx para que la app reaccione si se cambia el idioma
    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        translations: AppTranslation(),
        locale: lang.locale.value,
        theme: ThemeData.light(useMaterial3: true),
        darkTheme: ThemeData.dark(useMaterial3: true),
        home: const NoteListView(),
      ),
    );
  }
}
