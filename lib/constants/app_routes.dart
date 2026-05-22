import 'package:flutter/cupertino.dart';
import 'package:notes_manager/screens/add_note_screen.dart';
import 'package:notes_manager/screens/description_screen.dart';
import 'package:notes_manager/screens/edit_note_screen.dart';
import 'package:notes_manager/screens/home_screen.dart';

class AppRoutes {
  AppRoutes._();
  static const String home = '/home';
  static const String description = '/description';
  static const String addNote = '/addNote';
  static const String editNote = '/editNote';

  static getAppRoutes() => {
    home: (context) => HomeScreen(),
    addNote: (context) => AddNoteScreen(),
    editNote: (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      return EditNoteScreen(note: args);
    },
    description: (context) {
      final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      return DescriptionScreen(note: args);
    },
  };
}