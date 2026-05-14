import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import '../services/app_localizations.dart';

/// A custom Hijri date picker dialog built with Material 3.
class HijriDatePickerDialog extends StatefulWidget {
  final HijriCalendar initialDate;
  final int firstYear;
  final int lastYear;

  const HijriDatePickerDialog({
    super.key,
    required this.initialDate,
    this.firstYear = 1430,
    this.lastYear = 1460,
  });

  @override
  State<HijriDatePickerDialog> createState() => _HijriDatePickerDialogState();
}

class _HijriDatePickerDialogState extends State<HijriDatePickerDialog> {
  late int _selectedYear;
  late int _selectedMonth;
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedYear = widget.initialDate.hYear;
    _selectedMonth = widget.initialDate.hMonth;
    _selectedDay = widget.initialDate.hDay;
  }

  int _daysInMonth(int year, int month) {
    final cal = HijriCalendar();
    return cal.getDaysInMonth(year, month);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final daysInCurrentMonth = _daysInMonth(_selectedYear, _selectedMonth);
    if (_selectedDay > daysInCurrentMonth) {
      _selectedDay = daysInCurrentMonth;
    }

    final years = List.generate(
      widget.lastYear - widget.firstYear + 1,
      (i) => widget.firstYear + i,
    );

    final hijriMonths = loc.hijriMonths;

    return AlertDialog(
      backgroundColor: isDark ? const Color(0xFF1E2530) : Colors.white,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFD4A84B).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text('🌙', style: TextStyle(fontSize: 22)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              loc.selectHijriDate,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            // Year selector
            _buildDropdown(
              label: loc.year,
              value: _selectedYear,
              items: years.map((y) => DropdownMenuItem(value: y, child: Text('$y'))).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedYear = value);
              },
            ),
            const SizedBox(height: 14),
            // Month selector
            _buildDropdown(
              label: loc.month,
              value: _selectedMonth,
              items: List.generate(12, (i) {
                return DropdownMenuItem(
                  value: i + 1,
                  child: Text('${hijriMonths[i]} (${i + 1})'),
                );
              }),
              onChanged: (value) {
                if (value != null) setState(() => _selectedMonth = value);
              },
            ),
            const SizedBox(height: 14),
            // Day selector
            _buildDropdown(
              label: loc.day,
              value: _selectedDay,
              items: List.generate(daysInCurrentMonth, (i) {
                return DropdownMenuItem(
                  value: i + 1,
                  child: Text('${i + 1}'),
                );
              }),
              onChanged: (value) {
                if (value != null) setState(() => _selectedDay = value);
              },
            ),
            const SizedBox(height: 20),
            // Preview card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFD4A84B).withValues(alpha: 0.15),
                    const Color(0xFFD4A84B).withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFD4A84B).withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🌙 ', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '$_selectedDay ${hijriMonths[_selectedMonth - 1]} $_selectedYear',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(loc.cancel),
        ),
        FilledButton(
          onPressed: () {
            final hijri = HijriCalendar();
            hijri.hYear = _selectedYear;
            hijri.hMonth = _selectedMonth;
            hijri.hDay = _selectedDay;
            Navigator.pop(context, hijri);
          },
          child: Text(loc.ok),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required int value,
    required List<DropdownMenuItem<int>> items,
    required ValueChanged<int?> onChanged,
  }) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      items: items,
      onChanged: onChanged,
      isExpanded: true,
      borderRadius: BorderRadius.circular(14),
    );
  }
}

/// Shows a Hijri date picker dialog.
Future<HijriCalendar?> showHijriDatePickerDialog({
  required BuildContext context,
  required HijriCalendar initialDate,
  int firstYear = 1430,
  int lastYear = 1460,
}) {
  return showDialog<HijriCalendar>(
    context: context,
    builder: (context) => HijriDatePickerDialog(
      initialDate: initialDate,
      firstYear: firstYear,
      lastYear: lastYear,
    ),
  );
}
