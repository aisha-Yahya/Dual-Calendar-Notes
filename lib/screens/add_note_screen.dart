import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/note.dart';
import '../services/hive_service.dart';
import '../services/app_localizations.dart';
import '../widgets/hijri_date_picker.dart';

class AddNoteScreen extends StatefulWidget {
  final Note? note;

  const AddNoteScreen({super.key, this.note});

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late AnimationController _animController;

  bool _isHijri = false;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController =
        TextEditingController(text: widget.note?.content ?? '');

    if (widget.note != null) {
      _isHijri = widget.note!.isHijri;
      _selectedDate = widget.note!.date;
    }

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _selectGregorianDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectHijriDate() async {
    final picked = await showHijriDatePickerDialog(
      context: context,
      initialDate: HijriCalendar.fromDate(_selectedDate),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked.hijriToGregorian(
            picked.hYear, picked.hMonth, picked.hDay);
      });
    }
  }

  void _saveNote() {
    if (_formKey.currentState!.validate()) {
      final isUpdating = widget.note != null;
      final noteId = isUpdating ? widget.note!.id : const Uuid().v4();
      final loc = AppLocalizations.of(context);

      final newNote = Note(
        id: noteId,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        date: _selectedDate,
        isHijri: _isHijri,
      );

      if (isUpdating) {
        HiveService.updateNote(newNote);
      } else {
        HiveService.addNote(newNote);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(isUpdating ? loc.noteUpdated : loc.noteSaved),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Date label
    String dateLabel;
    String emoji;
    Color dateAccent;

    if (_isHijri) {
      emoji = '🌙';
      dateAccent = const Color(0xFFD4A84B);
      final hDate = HijriCalendar.fromDate(_selectedDate);
      final monthName = loc.hijriMonths[hDate.hMonth - 1];
      dateLabel = '${hDate.hDay} $monthName ${hDate.hYear}';
    } else {
      emoji = '📅';
      dateAccent = colorScheme.primary;
      dateLabel = DateFormat('dd MMMM yyyy', loc.locale.languageCode)
          .format(_selectedDate);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? loc.addNote : loc.editNote),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: FilledButton.icon(
              onPressed: _saveNote,
              icon: const Icon(Icons.check_rounded, size: 20),
              label: Text(loc.save),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Form(
          key: _formKey,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: _animController,
              curve: Curves.easeOutCubic,
            )),
            child: FadeTransition(
              opacity: _animController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title field
                  _buildSectionLabel(
                    context,
                    Icons.title_rounded,
                    loc.title,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                      hintText: loc.titleHint,
                      prefixIcon: Icon(Icons.edit_note_rounded,
                          color: colorScheme.primary.withValues(alpha: 0.6)),
                    ),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? loc.titleRequired
                        : null,
                  ),
                  const SizedBox(height: 24),

                  // Content field
                  _buildSectionLabel(
                    context,
                    Icons.notes_rounded,
                    loc.content,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _contentController,
                    decoration: InputDecoration(
                      hintText: loc.contentHint,
                      alignLabelWithHint: true,
                    ),
                    maxLines: 6,
                    style: theme.textTheme.bodyLarge,
                    validator: (value) => value == null || value.isEmpty
                        ? loc.contentRequired
                        : null,
                  ),
                  const SizedBox(height: 28),

                  // Date type section
                  _buildSectionLabel(
                    context,
                    Icons.calendar_month_rounded,
                    loc.dateType,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment<bool>(
                        value: false,
                        label: Text(loc.gregorian),
                        icon: const Icon(Icons.calendar_today_rounded, size: 18),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        label: Text(loc.hijri),
                        icon: const Icon(Icons.nightlight_round, size: 18),
                      ),
                    ],
                    selected: <bool>{_isHijri},
                    onSelectionChanged: (Set<bool> newSelection) {
                      setState(() {
                        _isHijri = newSelection.first;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date display card
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _isHijri ? _selectHijriDate : _selectGregorianDate,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              dateAccent.withValues(alpha: isDark ? 0.12 : 0.06),
                              dateAccent.withValues(alpha: isDark ? 0.05 : 0.02),
                            ],
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: dateAccent.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: dateAccent.withValues(alpha: isDark ? 0.2 : 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(emoji,
                                  style: const TextStyle(fontSize: 24)),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dateLabel,
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    loc.selectDate,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isDark
                                          ? Colors.grey.shade400
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.edit_calendar_rounded,
                              color: dateAccent.withValues(alpha: 0.7),
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Save button
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _saveNote,
                      icon: const Icon(Icons.save_rounded),
                      label: Text(
                        loc.saveNote,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(
      BuildContext context, IconData icon, String label) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
