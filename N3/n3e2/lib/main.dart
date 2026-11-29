import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:n3e2/pages/items_page.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // No Android, sqflite usa o SQLite do dispositivo; no Windows, usa FFI.
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'Minha Coleção', home: ItemsPage());
  }
}
