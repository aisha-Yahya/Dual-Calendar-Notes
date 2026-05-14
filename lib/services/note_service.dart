import '../models/note.dart';
import 'hive_service.dart';

/// Clean architecture wrapper for note operations.
class NoteService {
  static Future<void> addNote(Note note) => HiveService.addNote(note);

  static Future<void> updateNote(Note note) => HiveService.updateNote(note);

  static Future<void> deleteNote(String id) => HiveService.deleteNote(id);

  static List<Note> getAllNotes() => HiveService.getAllNotes();
}
