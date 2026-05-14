import 'package:flutter/material.dart';

/// Contains all app strings in Arabic and English.
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isArabic => locale.languageCode == 'ar';

  // --- General ---
  String get appTitle =>
      isArabic ? 'ملاحظات التقويم المزدوج' : 'Dual Calendar Notes';
  String get save => isArabic ? 'حفظ' : 'Save';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get ok => isArabic ? 'موافق' : 'OK';
  String get delete => isArabic ? 'حذف' : 'Delete';
  String get edit => isArabic ? 'تعديل' : 'Edit';

  // --- Home Screen ---
  String get noNotesYet =>
      isArabic ? 'لا توجد ملاحظات بعد' : 'No notes yet';
  String get noNotesSubtitle =>
      isArabic ? 'اضغط + لإضافة ملاحظتك الأولى' : 'Tap + to add your first note';
  String get addNote => isArabic ? 'إضافة ملاحظة' : 'Add Note';
  String get noteDeleted => isArabic ? 'تم حذف الملاحظة' : 'Note deleted';
  String get confirmDelete =>
      isArabic ? 'هل تريد حذف هذه الملاحظة؟' : 'Delete this note?';
  String get confirmDeleteSubtitle =>
      isArabic ? 'لا يمكن التراجع عن هذا الإجراء' : 'This action cannot be undone';
  String get yes => isArabic ? 'نعم' : 'Yes';
  String get no => isArabic ? 'لا' : 'No';
  String get noteSaved => isArabic ? 'تم حفظ الملاحظة' : 'Note saved';
  String get noteUpdated => isArabic ? 'تم تحديث الملاحظة' : 'Note updated';

  String notesCount(int count) {
    if (isArabic) {
      if (count == 0) return 'لا توجد ملاحظات';
      if (count == 1) return 'ملاحظة واحدة';
      if (count == 2) return 'ملاحظتان';
      if (count <= 10) return '$count ملاحظات';
      return '$count ملاحظة';
    }
    return '$count ${count == 1 ? 'note' : 'notes'}';
  }

  // --- Add/Edit Note Screen ---
  String get editNote => isArabic ? 'تعديل الملاحظة' : 'Edit Note';
  String get title => isArabic ? 'العنوان' : 'Title';
  String get content => isArabic ? 'المحتوى' : 'Content';
  String get titleHint =>
      isArabic ? 'أدخل عنوان الملاحظة...' : 'Enter note title...';
  String get contentHint =>
      isArabic ? 'اكتب ملاحظتك هنا...' : 'Write your note here...';
  String get titleRequired => isArabic ? 'العنوان مطلوب' : 'Title is required';
  String get contentRequired =>
      isArabic ? 'المحتوى مطلوب' : 'Content is required';
  String get dateType => isArabic ? 'نوع التاريخ' : 'Date Type';
  String get gregorian => isArabic ? 'ميلادي' : 'Gregorian';
  String get hijri => isArabic ? 'هجري' : 'Hijri';
  String get saveNote => isArabic ? 'حفظ الملاحظة' : 'Save Note';
  String get selectDate => isArabic ? 'اضغط لاختيار التاريخ' : 'Tap to select date';

  // --- Hijri Date Picker ---
  String get selectHijriDate =>
      isArabic ? 'اختر تاريخ هجري' : 'Select Hijri Date';
  String get year => isArabic ? 'السنة' : 'Year';
  String get month => isArabic ? 'الشهر' : 'Month';
  String get day => isArabic ? 'اليوم' : 'Day';

  // --- Theme ---
  String get darkMode => isArabic ? 'الوضع الليلي' : 'Dark Mode';
  String get lightMode => isArabic ? 'الوضع النهاري' : 'Light Mode';

  // Hijri month names
  List<String> get hijriMonths => isArabic
      ? const [
          'محرم', 'صفر', 'ربيع الأول', 'ربيع الثاني',
          'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان',
          'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
        ]
      : const [
          'Muharram', 'Safar', 'Rabi\' al-Awwal', 'Rabi\' al-Thani',
          'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', 'Sha\'ban',
          'Ramadan', 'Shawwal', 'Dhu al-Qi\'dah', 'Dhu al-Hijjah',
        ];

  // --- Settings ---
  String get language => isArabic ? 'اللغة' : 'Language';
  String get arabic => isArabic ? 'العربية' : 'Arabic';
  String get english => isArabic ? 'الإنجليزية' : 'English';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
