import 'package:flutter/material.dart';
import 'screens/notes_home_screen.dart';
import 'services/notes_storage.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(NotesApp(storage: NotesStorage()));
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key, required this.storage});

  final NotesStorage storage;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Notes & Tasks',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: NotesHomeScreen(storage: storage),
    );
  }
}
