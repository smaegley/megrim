import 'dart:math' as math;
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:megrim/analytics/correlations.dart';
import 'package:megrim/analytics/dashboard.dart';
import 'package:megrim/database/database.dart';
import 'package:megrim/l10n/formats.dart';
import 'package:megrim/l10n/l10n.dart';
import 'package:megrim/services/report_content.dart';
import 'package:megrim/services/report_pdf.dart';
import 'package:pdf/pdf.dart';

/// Backlog #32: the report's calendar page. What each day shows is decided in report_content,
/// from the same day rules as the History calendar.
MigraineEvent event(String id, DateTime started, {DateTime? ended, int? severity, bool? headache}) =>
    MigraineEvent(
      id: id,
      startedAt: started,
      endedAt: ended,
      severity: severity,
      headachePresent: headache,
      createdAt: started,
      updatedAt: started,
    );

final now = DateTime(2026, 10, 5, 9);

ReportCalendar? calendar(List<MigraineEvent> events, {AppLocalizations? l10n}) =>
    buildReportContent(
      dash: computeDashboard([
        for (final e in events) EventStat(startedAt: e.startedAt, endedAt: e.endedAt),
      ], now: now),
      corr: const CorrelationResult(available: true),
      events: events,
      appVersion: '1.0.9',
      now: now,
      l10n: l10n,
    ).calendar;

void main() {
  test('no entries: no calendar page', () {
    expect(calendar(const []), isNull);
  });

  test('twelve months, newest first, ending with the month the report is made in', () {
    final cal = calendar([event('a', DateTime(2026, 9, 3, 10), severity: 5)])!;
    final fmt = Formats.forL10n(englishL10n);
    expect(cal.months, hasLength(12));
    expect(cal.months.first.title, fmt.monthYear(DateTime(2026, 10)));
    expect(cal.months.last.title, fmt.monthYear(DateTime(2025, 11)));
    expect(cal.months[1].days, hasLength(30)); // September
    expect(cal.months[8].days, hasLength(28)); // February 2026
  });

  test('an entry older than twelve months is outside the window', () {
    final cal = calendar([
      event('old', DateTime(2025, 10, 20, 10), severity: 9),
      event('new', DateTime(2026, 9, 3, 10), severity: 5),
    ])!;
    final shaded = [
      for (final m in cal.months)
        for (final d in m.days)
          if (d != ReportCalendarMark.blank && d != ReportCalendarMark.future) d,
    ];
    expect(shaded, [ReportCalendarMark.band1]);
  });

  test('the four bands are 1–3, 4–5, 6–7 and 8–10', () {
    final cal = calendar([
      for (var sev = 1; sev <= 10; sev++) event('s$sev', DateTime(2026, 9, sev, 10), severity: sev),
    ])!;
    final september = cal.months[1].days;
    expect(september.sublist(0, 10), [
      ReportCalendarMark.band0,
      ReportCalendarMark.band0,
      ReportCalendarMark.band0,
      ReportCalendarMark.band1,
      ReportCalendarMark.band1,
      ReportCalendarMark.band2,
      ReportCalendarMark.band2,
      ReportCalendarMark.band3,
      ReportCalendarMark.band3,
      ReportCalendarMark.band3,
    ]);
    expect(september[10], ReportCalendarMark.blank);
  });

  test('a migraine crossing a month boundary shades every day it covers, in both months', () {
    final cal = calendar([
      event('span', DateTime(2026, 8, 30, 22), ended: DateTime(2026, 9, 2, 6), severity: 8),
    ])!;
    final august = cal.months[2].days, september = cal.months[1].days;
    expect(august[28], ReportCalendarMark.blank); // the 29th
    expect(august[29], ReportCalendarMark.band3); // the 30th
    expect(august[30], ReportCalendarMark.band3); // the 31st
    expect(september[0], ReportCalendarMark.band3);
    expect(september[1], ReportCalendarMark.band3);
    expect(september[2], ReportCalendarMark.blank);
  });

  test('two migraines on one day: the day takes the more severe', () {
    final cal = calendar([
      event('mild', DateTime(2026, 9, 3, 8), severity: 2),
      event('bad', DateTime(2026, 9, 3, 20), severity: 9),
    ])!;
    expect(cal.months[1].days[2], ReportCalendarMark.band3);
  });

  test('an attack without headache is outlined, not shaded', () {
    final cal = calendar([event('nh', DateTime(2026, 9, 3, 8), headache: false)])!;
    expect(cal.months[1].days[2], ReportCalendarMark.unrated);
  });

  test('days after the report date are left empty; the day itself is not', () {
    final cal = calendar([event('a', DateTime(2026, 10, 5, 8), severity: 6)])!;
    final october = cal.months.first.days;
    expect(october[3], ReportCalendarMark.blank); // the 4th
    expect(october[4], ReportCalendarMark.band2); // the 5th, the report date
    expect(october.sublist(5), everyElement(ReportCalendarMark.future));
  });

  test('the first weekday follows the region, and the 1st lines up under it', () {
    // 1 September 2026 is a Tuesday.
    final us = calendar([event('a', DateTime(2026, 9, 3, 8), severity: 5)])!;
    expect(us.weekdays.first, 'S'); // Sunday first in the US
    expect(us.months[1].leadingBlanks, 2);
    final cs = calendar([event('a', DateTime(2026, 9, 3, 8), severity: 5)],
        l10n: lookupAppLocalizations(const Locale('cs')))!;
    expect(cs.weekdays, hasLength(7));
    expect(cs.months[1].leadingBlanks, 1); // Monday first
  });

  test('the band colours get darker in even steps, so they keep their order in greyscale', () {
    double lightness(PdfColor c) {
      double lin(double v) => v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055).pow(2.4);
      final y = 0.2126 * lin(c.red) + 0.7152 * lin(c.green) + 0.0722 * lin(c.blue);
      return 116 * y.pow(1 / 3) - 16; // CIE L*
    }

    final l = kCalendarBandColors.map(lightness).toList();
    for (var i = 0; i + 1 < l.length; i++) {
      expect(l[i] - l[i + 1], greaterThan(15), reason: 'band $i against band ${i + 1}');
    }
    expect(kCalendarBandRanges, hasLength(kCalendarBandColors.length));
  });
}

extension on double {
  double pow(double e) => math.pow(this, e).toDouble();
}
