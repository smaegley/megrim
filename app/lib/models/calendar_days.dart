/// Which calendar days a migraine covers and how severe each day was: shared by the History
/// calendar and the PDF report's calendar page (backlog #32), so the two can't disagree.
library;

import 'package:intl/intl.dart';

import '../database/database.dart';
import 'event_time.dart';

/// Every local calendar day [e] covers — see [daysCovered], which Analytics' monthly migraine-day
/// counts share (backlog #17) so the two can't disagree.
List<DateTime> localDaysSpanned(MigraineEvent e) =>
    daysCovered(e.startedAt, e.startedAtOffsetMin, e.endedAt, e.endedAtOffsetMin);

/// The key the calendar maps use for a local day: 'yyyy-MM-d' (the day is not zero-padded).
String calendarDayKey(DateTime localDay) =>
    '${DateFormat('yyyy-MM').format(localDay)}-${localDay.day}';

/// Max recorded severity per local day, keyed by [calendarDayKey]. A day with multiple events
/// keeps its most severe entry rather than whichever event was iterated last (which could
/// overwrite a real severity with null and grey out the day). A multi-day event applies its
/// severity to every day it spans. A day present with a null value had a migraine with no
/// severity: an attack without headache, or one whose severity wasn't recorded.
Map<String, int?> severityByLocalDay(Iterable<MigraineEvent> events) {
  final out = <String, int?>{};
  for (final e in events) {
    for (final day in localDaysSpanned(e)) {
      final key = calendarDayKey(day);
      final sev = e.severity;
      final prev = out[key];
      if (sev != null && (prev == null || sev > prev)) {
        out[key] = sev;
      } else {
        out.putIfAbsent(key, () => null);
      }
    }
  }
  return out;
}

/// The report calendar's four severity bands (1–3, 4–5, 6–7, 8–10), the same cut points as the
/// app's severity colours: 0 is the mildest band, 3 the most severe.
int severityBand(int severity) => severity <= 3 ? 0 : (severity <= 5 ? 1 : (severity <= 7 ? 2 : 3));
