import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';

class HiveService {
  static const String _boxName = 'notesBox';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(NoteAdapter());
    await Hive.openBox<Note>(_boxName);
  }

  static Box<Note> getBox() {
    return Hive.box<Note>(_boxName);
  }

  static Future<void> addNote(Note note) async {
    final box = getBox();
    await box.put(note.id, note);
  }

  static Future<void> deleteNote(String id) async {
    final box = getBox();
    await box.delete(id);
  }

  static Future<void> updateNote(Note note) async {
    final box = getBox();
    await box.put(note.id, note);
  }

  static List<Note> getAllNotes() {
    final box = getBox();
    final notes = box.values.toList();
    // Sort by date descending
    notes.sort((a, b) => b.date.compareTo(a.date));
    return notes;
  }
}
