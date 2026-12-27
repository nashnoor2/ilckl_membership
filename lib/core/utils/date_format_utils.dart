import 'package:intl/intl.dart';

import '../constants/app_constants.dart';

class DateFormatUtils {
  DateFormatUtils._();

  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _displayDate = DateFormat('d MMM yyyy');
  static final DateFormat _displayFullDate = DateFormat('EEEE, d MMMM yyyy');
  static final DateFormat _displayDateTime = DateFormat('d MMM yyyy, h:mm a');
  static final DateFormat _monthShort = DateFormat('MMM');
  static final DateFormat _dayNum = DateFormat('d');

  static DateTime toMyt(DateTime dt) => dt.toUtc().add(AppConstants.mytOffset);

  static String formatIsoDate(DateTime? dt) {
    if (dt == null) return '';
    return _isoDate.format(dt);
  }

  static String formatDisplayDate(DateTime? dt, {String fallback = '—'}) {
    if (dt == null) return fallback;
    return _displayDate.format(dt);
  }

  static String formatDisplayDateString(String? raw, {String fallback = '—'}) {
    if (raw == null || raw.trim().isEmpty) return fallback;
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    return _displayDate.format(parsed);
  }

  static String formatFullEventDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Date TBA';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    return _displayFullDate.format(parsed);
  }

  static String formatEventMonthShort(String? raw) {
    final parsed = raw != null ? DateTime.tryParse(raw.trim()) : null;
    if (parsed == null) return 'TBA';
    return _monthShort.format(parsed).toUpperCase();
  }

  static String formatEventDay(String? raw) {
    final parsed = raw != null ? DateTime.tryParse(raw.trim()) : null;
    if (parsed == null) return '—';
    return _dayNum.format(parsed);
  }

  static String formatEventTimeRange(String? startTime, String? endTime) {
    final s = _formatClock(startTime);
    final e = _formatClock(endTime);
    if (s.isEmpty && e.isEmpty) return 'Time TBA';
    if (e.isEmpty) return '$s MYT';
    if (s.isEmpty) return '$e MYT';
    return '$s – $e MYT';
  }

  static String _formatClock(String? hhmm) {
    if (hhmm == null || hhmm.trim().isEmpty) return '';
    final parts = hhmm.trim().split(':');
    if (parts.length < 2) return hhmm.trim();
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return hhmm.trim();
    final temp = DateTime(2026, 1, 1, hour, minute);
    return DateFormat('h:mm a').format(temp);
  }

  static String formatMytTimestamp(DateTime? utcOrIso) {
    if (utcOrIso == null) return '—';
    final myt = toMyt(utcOrIso);
    return '${_displayDateTime.format(myt)} MYT';
  }

  static String formatMytTimestampString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    return formatMytTimestamp(parsed);
  }
}
