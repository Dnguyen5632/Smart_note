import 'package:flutter/material.dart';
import 'services/note_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final noteService = NoteService();
  await noteService.init();
  runApp(MainApp(noteService: noteService));
}

class MainApp extends StatelessWidget {
  final NoteService noteService;

  const MainApp({super.key, required this.noteService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Note',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: HomeScreen(noteService: noteService),
    );
  }
}
