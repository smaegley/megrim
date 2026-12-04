import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../database/database.dart';
import '../enrichment/enrichment_service.dart' show kEnrichNoLocation;
import '../l10n/data_labels.dart';
import '../l10n/formats.dart';
import '../l10n/l10n.dart';
import '../models/attack_details.dart';
import '../models/decimal_input.dart';
import '../models/event_time.dart';
import '../models/home_location.dart';
import '../models/json_fields.dart';
import '../models/med_entry.dart';
import '../models/medications.dart' show medClassName;
import '../models/relief_entry.dart';
import '../repositories/megrim_repository.dart';
import '../widgets/location_picker.dart';
import '../widgets/med_class_picker.dart';
import '../widgets/severity_badge.dart' show StatusColors;
import 'manage_vocab_screen.dart';
import 'medications_screen.dart';

/// Seed for an entry that does not exist yet (issue #12). Event Detail opens on it and inserts the
/// row only when the user taps Save, so backing out of "Add past entry" or an empty Calendar day
/// leaves nothing behind. Previously the row (and its enrichment fetch) was created before the
/// editor even opened, so every abandoned editor left an empty entry.
class EventDraft {
  /// Local time.
  final DateTime startedAt;
  final DateTime? endedAt;
  final double? geoLat;
  final double? geoLon;
  final String? geoLabel;
  const EventDraft({
    required this.startedAt,
    this.endedAt,
    this.geoLat,
    this.geoLon,
    this.geoLabel,
  });
}

DateTime? buildEndedAt({
  required DateTime? currentEnd,
  required bool endTouched,
  required DateTime oldStart,
  required DateTime newStart,
}) {
  if (currentEnd != null && !endTouched) {
    return currentEnd.add(newStart.difference(oldStart));
  }
  return currentEnd;
}

/// Event Detail (SPEC §4.4): edit all fields; chips from user vocab; shows the computed
/// enrichment. Start/end time and the recorded location are editable so an entry can be recreated
/// after the fact (review item #4). Saving re-enqueues enrichment (date/location may have changed).
class EventDetailScreen extends StatefulWidget {
  final MegrimRepository repo;

  /// The existing entry to edit, or null when editing a [draft].
  final String? eventId;

  /// A not-yet-saved entry (issue #12); exactly one of this and [eventId] is set.
  final EventDraft? draft;
  const EventDetailScreen({super.key, required this.repo, this.eventId, this.draft})
      : assert((eventId == null) != (draft == null),
            'EventDetailScreen needs exactly one of eventId or draft');

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _loaded = false;
  DerivedFactor? _derived;
  bool _weatherEnrichmentOn = true;
  List<String> _triggerVocab = const [];
  List<String> _locationVocab = const [];
  List<String> _medVocab = const [];
  List<String> _symptomVocab = const [];
  List<String> _reliefVocab = const [];
  Map<String, String> _medClasses = const {};

  // Wall-clock times in the zone the entry belongs to (issue #17): an entry keeps the zone it was
  // logged in, so editing it abroad adjusts its wall clock there rather than re-basing it on the
  // phone's current zone. _startedAt/_endedAt are naive local DateTimes for the pickers; the
  // offsets say which zone they are read in when saving.
  DateTime _startedAt = DateTime.now();
  DateTime? _endedAt;
  int _startOffset = offsetMinutesOf();
  int? _endOffset;
  bool _endTouched = false;
  double? _geoLat;
  double? _geoLon;
  String? _geoLabel;
  int? _severity;

  /// Backlog #26. A new entry starts at "Yes", like Quick Log; an existing one shows what it has.
  bool? _headache = true;

  /// Backlog #22a: one of [EventImpact]'s values, or null.
  String? _impact;
  bool? _aura;
  int? _stress;
  final _sleep = TextEditingController();
  final _notes = TextEditingController();
  final _auraDescription = TextEditingController();
  final Set<String> _locations = {};
  final Set<String> _triggers = {};
  final Set<String> _symptoms = {};
  final List<MedEntry> _meds = [];
  final List<ReliefEntry> _relief = [];
  final List<String> _foods = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _sleep.dispose();
    _notes.dispose();
    _auraDescription.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await _loadVocab();
    final weatherOn = await widget.repo.weatherEnrichmentEnabled;
    final draft = widget.draft;
    if (draft != null) {
      if (!mounted) return;
      setState(() {
        _loaded = true;
        _weatherEnrichmentOn = weatherOn;
        _startedAt = draft.startedAt;
        _endedAt = draft.endedAt;
        _startOffset = offsetMinutesOf(draft.startedAt);
        _endOffset =
            draft.endedAt == null ? null : offsetMinutesOf(draft.endedAt!);
        _geoLat = draft.geoLat;
        _geoLon = draft.geoLon;
        _geoLabel = draft.geoLabel;
      });
      return;
    }
    final e = await widget.repo.getEvent(widget.eventId!);
    final d = await widget.repo.getDerived(widget.eventId!);
    if (!mounted || e == null) return;
    setState(() {
      _loaded = true;
      _derived = d;
      _weatherEnrichmentOn = weatherOn;
      _startedAt = wallClockNaive(e.startedAt, e.startedAtOffsetMin);
      _endedAt = e.endedAt == null
          ? null
          : wallClockNaive(e.endedAt!, e.endedAtOffsetMin ?? e.startedAtOffsetMin);
      // A pre-v2 row (no stored offset) is read in the phone's zone — saving it then records
      // that zone, so the row is pinned from the first edit on.
      _startOffset =
          e.startedAtOffsetMin ?? offsetMinutesOf(e.startedAt.toLocal());
      _endOffset = e.endedAt == null
          ? null
          : e.endedAtOffsetMin ??
              e.startedAtOffsetMin ??
              offsetMinutesOf(e.endedAt!.toLocal());
      _geoLat = e.geoLat;
      _geoLon = e.geoLon;
      _geoLabel = e.geoLabel;
      _severity = e.severity;
      _headache = e.headachePresent;
      _impact = e.impact;
      _aura = e.auraPresent;
      _stress = e.stressLevel;
      final sleep = e.sleepHoursPrior;
      _sleep.text = sleep == null ? '' : Formats.of(context).decimalInput(sleep);
      _notes.text = e.notes ?? '';
      _auraDescription.text = e.auraDescription ?? '';
      _locations
        ..clear()
        ..addAll(decodeStringList(e.locationHead));
      _triggers
        ..clear()
        ..addAll(decodeStringList(e.triggersSuspected));
      _symptoms
        ..clear()
        ..addAll(decodeStringList(e.symptoms));
      _foods
        ..clear()
        ..addAll(decodeStringList(e.foodsNotable));
      _meds
        ..clear()
        ..addAll(decodeMeds(e.medsTaken));
      _relief
        ..clear()
        ..addAll(decodeRelief(e.reliefTried));
    });
  }

  /// Vocab lists only. Re-run after the Manage screen so new chips appear without touching the
  /// fields being edited: re-running the full load would silently discard unsaved edits, and for
  /// a draft would reset it to its seed.
  Future<void> _loadVocab() async {
    final triggers = await widget.repo.vocab(VocabKind.trigger);
    final locations = await widget.repo.vocab(VocabKind.headLocation);
    final meds = await widget.repo.vocab(VocabKind.medication);
    final symptoms = await widget.repo.vocab(VocabKind.symptom);
    final relief = await widget.repo.vocab(VocabKind.relief);
    final classes = await widget.repo.medicationClasses();
    if (!mounted) return;
    setState(() {
      _symptomVocab = symptoms;
      _reliefVocab = relief;
      _medClasses = classes;
      _triggerVocab = triggers;
      _locationVocab = locations;
      _medVocab = meds;
    });
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final startInstant = instantOf(_startedAt, _startOffset);
    final endInstant =
        _endedAt == null ? null : instantOf(_endedAt!, _endOffset ?? _startOffset);
    if (endInstant != null && endInstant.isBefore(startInstant)) {
      messenger.showSnackBar(
          SnackBar(content: Text(l.entryEndBeforeStart)));
      return;
    }
    // Without a headache there is no pain to rate or place (backlog #26): those fields are hidden
    // and cleared, and the day's burden goes in Impact instead.
    final headache = hasHeadache(_headache);
    final fields = MigraineEventsCompanion(
      startedAt: Value(startInstant),
      endedAt: Value(endInstant),
      startedAtOffsetMin: Value(_startOffset),
      endedAtOffsetMin: Value(_endedAt == null ? null : _endOffset ?? _startOffset),
      headachePresent: Value(_headache),
      severity: Value(headache ? _severity : null),
      impact: Value(_impact),
      symptoms: Value(encodeStringList(_symptoms.toList())),
      auraPresent: Value(_aura),
      auraDescription:
          Value(_auraDescription.text.isEmpty ? null : _auraDescription.text),
      stressLevel: Value(_stress),
      sleepHoursPrior: Value(parseDecimalInput(_sleep.text)),
      notes: Value(_notes.text.isEmpty ? null : _notes.text),
      locationHead: Value(headache ? encodeStringList(_locations.toList()) : null),
      triggersSuspected: Value(encodeStringList(_triggers.toList())),
      foodsNotable: Value(encodeStringList(_foods)),
      medsTaken: Value(encodeMeds(_meds)),
      reliefTried: Value(encodeRelief(_relief)),
      geoLat: Value(_geoLat),
      geoLon: Value(_geoLon),
      geoLabel: Value(_geoLabel),
    );
    final String id;
    if (widget.draft != null) {
      // Draft mode: this is the first and only write for a new entry (issue #12). insertEvent
      // enqueues enrichment itself.
      id = await widget.repo.insertEvent(fields);
    } else {
      id = widget.eventId!;
      await widget.repo.updateEvent(fields.copyWith(id: Value(id)));
      // Date and/or location may change enrichment inputs — re-enqueue (local, not an API POST).
      await widget.repo.enrichment.enqueue(id);
    }
    widget.repo.processEnrichmentQueue().catchError((_) {});
    // An entry wins over a check-in for the same day (backlog #16): the check-ins on the days it
    // covers go, with undo in case the dates were wrong.
    final removed = await widget.repo.removeCheckinsCoveredBy(id);
    if (removed.isNotEmpty) {
      final n = removed.length;
      messenger.showSnackBar(SnackBar(
        content: Text(l.entryCheckinsRemoved(n)),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
            label: l.commonUndo, onPressed: () => widget.repo.restoreCheckins(removed)),
      ));
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    if (widget.draft != null) {
      // Nothing has been written yet — discarding a draft is just leaving.
      Navigator.of(context).pop();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.entryDeleteTitle),
        content: Text(context.l10n.entryDeleteBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(MaterialLocalizations.of(context).deleteButtonTooltip,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final removed = await widget.repo.deleteEvent(widget.eventId!);
    if (!mounted) return;
    Navigator.of(context).pop();
    if (removed != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(context.l10n.entryDeleted),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: context.l10n.commonUndo,
          onPressed: () => widget.repo.restoreEvent(removed.event, removed.derived),
        ),
      ));
    }
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final base = isStart ? _startedAt : (_endedAt ?? _startedAt);
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(now.year - 20),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (!mounted) return;
    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time?.hour ?? base.hour,
      time?.minute ?? base.minute,
    );
    setState(() {
      if (isStart) {
        _endedAt = buildEndedAt(
          currentEnd: _endedAt,
          endTouched: _endTouched,
          oldStart: _startedAt,
          newStart: picked,
        );
        _startedAt = picked;
      } else {
        _endedAt = picked;
        _endTouched = true;
      }
    });
  }

  Future<void> _editLocation() async {
    HomeLocation? picked;
    final recent = await widget.repo.recentLocations();
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.entryRecordedLocation),
        content: SizedBox(
          width: 400,
          child: LocationPickerField(
            initial: (_geoLat != null && _geoLon != null)
                ? HomeLocation(lat: _geoLat!, lon: _geoLon!, label: _geoLabel ?? '')
                : null,
            recentLocations: recent,
            onSelected: (loc) => picked = loc,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.entryUseLocation)),
        ],
      ),
    );
    if (confirmed == true && picked != null) {
      setState(() {
        _geoLat = picked!.lat;
        _geoLon = picked!.lon;
        _geoLabel = picked!.label;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final isDraft = widget.draft != null;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(isDraft ? l.entryTitleNew : l.entryTitleEdit),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: isDraft ? l.entryDiscard : l.entryDeleteTooltip,
            onPressed: _delete,
          ),
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: MaterialLocalizations.of(context).saveButtonLabel,
            onPressed: _save,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _dateTimeTile(
            label: l.entryStarted,
            value: _startedAt,
            onTap: () => _pickDateTime(isStart: true),
          ),
          _dateTimeTile(
            label: l.entryEnded,
            value: _endedAt,
            onTap: () => _pickDateTime(isStart: false),
            onClear: _endedAt == null ? null : () => setState(() { _endedAt = null; _endTouched = true; }),
            emptyHint: l.entryOngoingHint,
          ),
          _locationTile(),
          const Divider(height: 24),

          Text(l.entryHeadacheQuestion),
          HeadacheSelector(
            value: _headache,
            onChanged: (v) => setState(() => _headache = v),
          ),
          if (hasHeadache(_headache)) ...[
            const SizedBox(height: 16),
            Text(l.entrySeverityValue('${_severity ?? '—'}')),
            Slider(
              value: (_severity ?? 5).toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              label: '${_severity ?? 5}',
              onChanged: (v) => setState(() => _severity = v.round()),
            ),
            _sectionHeader(l.entryHeadLocation, VocabKind.headLocation),
            _chips(_locationVocab, _locations),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l.entryNoHeadacheNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),

          const SizedBox(height: 16),
          Text(l.entryImpactTitle),
          Text(l.entryImpactQuestion,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          SegmentedButton<String>(
            segments: [
              for (final v in EventImpact.all)
                ButtonSegment(value: v, label: Text(impactLabel(context.l10n, v))),
            ],
            selected: {?_impact},
            emptySelectionAllowed: true,
            onSelectionChanged: (s) => setState(() => _impact = s.isEmpty ? null : s.first),
          ),
          if (_impact != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(impactExplanation(context.l10n, _impact!),
                  style: Theme.of(context).textTheme.bodySmall),
            ),

          const SizedBox(height: 16),
          Text(l.entryAura),
          SegmentedButton<int>(
            key: const Key('aura-selector'),
            segments: [
              ButtonSegment(value: 1, label: Text(l.commonYes)),
              ButtonSegment(value: 0, label: Text(l.commonNo)),
              ButtonSegment(value: -1, label: Text(l.commonUnknown)),
            ],
            selected: {_aura == null ? -1 : (_aura! ? 1 : 0)},
            onSelectionChanged: (s) => setState(() {
              final v = s.first;
              _aura = v == -1 ? null : v == 1;
            }),
          ),
          if (_aura == true) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _auraDescription,
              decoration: InputDecoration(
                labelText: l.entryAuraDescription,
                hintText: l.entryAuraHint,
                border: OutlineInputBorder(),
              ),
            ),
          ],

          _sectionHeader(l.entrySymptoms, VocabKind.symptom),
          _chips(_symptomVocab, _symptoms),

          _sectionHeader(l.entryTriggers, VocabKind.trigger),
          _chips(_triggerVocab, _triggers),

          _plainSectionHeader(l.entryFoods),
          _foodsSection(),

          _sectionHeader(l.entryMedications, VocabKind.medication),
          _medsSection(),

          _sectionHeader(l.entryRelief, VocabKind.relief),
          _reliefSection(),

          const SizedBox(height: 16),
          TextField(
            controller: _sleep,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
                labelText: l.entrySleepHours, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          Text(l.entryStressValue('${_stress ?? '—'}')),
          Slider(
            value: (_stress ?? 3).toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: '${_stress ?? 3}',
            onChanged: (v) => setState(() => _stress = v.round()),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notes,
            maxLines: 4,
            decoration:
                InputDecoration(labelText: l.entryNotes, border: const OutlineInputBorder()),
          ),

          const Divider(height: 32),
          _enrichmentCard(),
        ],
      ),
    );
  }

  Widget _dateTimeTile({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
    VoidCallback? onClear,
    String? emptyHint,
  }) {
    final fmt = Formats.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.schedule),
      title: Text(label),
      subtitle: Text(value != null ? fmt.dateWeekdayTime(value) : (emptyHint ?? '—')),
      trailing: onClear != null
          ? IconButton(
              icon: const Icon(Icons.clear),
              tooltip: context.l10n.entryClearEnd,
              onPressed: onClear,
            )
          : const Icon(Icons.edit_outlined),
      onTap: onTap,
    );
  }

  Widget _locationTile() {
    final subtitle = (_geoLabel != null && _geoLabel!.isNotEmpty)
        ? '$_geoLabel'
            '${_geoLat != null && _geoLon != null ? ' (${_geoLat!.toStringAsFixed(2)}, ${_geoLon!.toStringAsFixed(2)})' : ''}'
        : (_geoLat != null && _geoLon != null)
            ? '(${_geoLat!.toStringAsFixed(2)}, ${_geoLon!.toStringAsFixed(2)})'
            : context.l10n.entryLocationNotSet;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.place_outlined),
      title: Text(context.l10n.entryRecordedLocation),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.edit_outlined),
      onTap: _editLocation,
    );
  }

  Widget _sectionHeader(String title, String kind) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Expanded: a longer heading in another language wraps instead of overflowing.
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
            TextButton(
              onPressed: () async {
                await Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => kind == VocabKind.medication
                      ? MedicationsScreen(repo: widget.repo)
                      : ManageVocabScreen(repo: widget.repo, kind: kind, title: title),
                ));
                await _loadVocab();
              },
              child: Text(context.l10n.commonManage),
            ),
          ],
        ),
      );

  /// A section header without a "Manage" link, for fields not backed by a vocab kind.
  Widget _plainSectionHeader(String title) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 4),
        child: Text(title, style: Theme.of(context).textTheme.titleSmall),
      );

  /// Notable foods for this event (SPEC §3.1 `foods_notable`): a free-text tag list, distinct
  /// from the vocab-backed chip pickers above — there's no shared "food" vocabulary to choose
  /// from, so entries are typed rather than selected.
  Widget _foodsSection() {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (var i = 0; i < _foods.length; i++)
          InputChip(
            label: Text(_foods[i]),
            onDeleted: () => setState(() => _foods.removeAt(i)),
          ),
        ActionChip(
          avatar: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.entryAddFood),
          onPressed: _addFood,
        ),
      ],
    );
  }

  Future<void> _addFood() async {
    final value =
        await _promptText(context.l10n.entryAddFood, hint: context.l10n.entryFoodHint);
    if (value != null && value.isNotEmpty && !_foods.contains(value)) {
      setState(() => _foods.add(value));
    }
  }

  Future<String?> _promptText(String title, {String? hint}) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(context.l10n.commonAdd),
          ),
        ],
      ),
    );
  }

  Widget _chips(List<String> vocab, Set<String> selected) {
    // Chips shown = vocab ∪ values present on the event (SPEC §3.4).
    final all = {...vocab, ...selected}.toList();
    return Wrap(
      spacing: 8,
      children: [
        for (final v in all)
          FilterChip(
            label: Text(dataLabel(context.l10n, v)),
            selected: selected.contains(v),
            onSelected: (on) => setState(() {
              if (on) {
                selected.add(v);
              } else {
                selected.remove(v);
              }
            }),
          ),
      ],
    );
  }

  /// Medications taken for this event: a list of rich entries (name + optional dose, time,
  /// "helped?"), plus an add button. Backed by the `medication` vocab, which is learned from
  /// whatever names are entered here (SPEC §3.4). Writes the `meds_taken` JSON that export/CSV emit.
  Widget _medsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _meds.length; i++) _medTile(i),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _editMed(),
            icon: const Icon(Icons.add, size: 18),
            label: Text(context.l10n.entryAddMedication),
          ),
        ),
      ],
    );
  }

  Widget _medTile(int index) {
    final m = _meds[index];
    final cls = _medClasses[m.name];
    final parts = <String>[
      if (cls != null) medClassName(context.l10n, cls),
      if (m.dose != null && m.dose!.isNotEmpty) m.dose!,
      if (m.time != null) _fmtMedTime(m.time!),
    ];
    final subtitle = parts.join(' · ');
    // Fixed status palette (works on both light/dark surfaces; the icon carries the meaning);
    // unknown uses a theme-muted tone.
    final (helpIcon, helpColor) = switch (m.helped) {
      true => (Icons.thumb_up_outlined, StatusColors.good),
      false => (Icons.thumb_down_outlined, StatusColors.serious),
      null => (Icons.help_outline, Theme.of(context).colorScheme.onSurfaceVariant),
    };
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        dense: true,
        leading: Icon(helpIcon, color: helpColor),
        title: Text(m.name),
        subtitle: subtitle.isEmpty ? null : Text(subtitle),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          tooltip: context.l10n.entryRemoveMedication,
          onPressed: () => setState(() => _meds.removeAt(index)),
        ),
        onTap: () => _editMed(index: index),
      ),
    );
  }

  /// Format an ISO-8601 UTC med time for display in the device's local zone, with the date when
  /// it isn't the entry's start day (a dose on day 2 of a long attack).
  String _fmtMedTime(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final local = dt.toLocal();
    final sameDay = local.year == _startedAt.year &&
        local.month == _startedAt.month &&
        local.day == _startedAt.day;
    final fmt = Formats.of(context);
    return sameDay ? fmt.time(local) : fmt.dayMonthWeekdayTime(local);
  }

  /// The last day a dose can fall on: the end's day, or today for an ongoing entry.
  DateTime get _lastDoseDay {
    final end = _endedAt ?? DateTime.now();
    final last = DateTime(end.year, end.month, end.day);
    final first = DateTime(_startedAt.year, _startedAt.month, _startedAt.day);
    return last.isBefore(first) ? first : last;
  }

  /// Add (index null) or edit an existing medication entry. New names are learned into the
  /// `medication` vocab so they appear as suggestions next time.
  Future<void> _editMed({int? index}) async {
    final result = await showDialog<MedEntry>(
      context: context,
      builder: (_) => _MedEditDialog(
        vocab: _medVocab,
        initial: index == null ? null : _meds[index],
        eventDay: _startedAt,
        lastDay: _lastDoseDay,
      ),
    );
    if (result == null || !mounted) return;
    if (result.name.trim().isEmpty) return;
    if (!_medVocab.contains(result.name)) {
      await widget.repo.addVocab(VocabKind.medication, result.name);
      if (!mounted) return;
      setState(() => _medVocab = [..._medVocab, result.name]);
      // The first time a name is entered, ask for its class (backlog #18). Skippable: dismiss it
      // or pick "Not set", and Settings › Medications or the Analytics card can set it later.
      if (await widget.repo.medicationClassOf(result.name) == null && mounted) {
        final picked = await showMedClassPicker(context, name: result.name);
        if (picked?.cls != null) {
          await widget.repo.setMedicationClass(result.name, picked!.cls);
          final classes = await widget.repo.medicationClasses();
          if (mounted) setState(() => _medClasses = classes);
        }
      }
      if (!mounted) return;
    }
    setState(() {
      if (index == null) {
        _meds.add(result);
      } else {
        _meds[index] = result;
      }
    });
  }

  /// Non-drug relief tried for this event (backlog #19), laid out like Medications: one tile per
  /// method with its "helped?" answer. Backed by the `relief` vocab; new names are learned.
  Widget _reliefSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _relief.length; i++) _reliefTile(i),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _editRelief(),
            icon: const Icon(Icons.add, size: 18),
            label: Text(context.l10n.entryAddRelief),
          ),
        ),
      ],
    );
  }

  Widget _reliefTile(int index) {
    final r = _relief[index];
    final (helpIcon, helpColor) = switch (r.helped) {
      true => (Icons.thumb_up_outlined, StatusColors.good),
      false => (Icons.thumb_down_outlined, StatusColors.serious),
      null => (Icons.help_outline, Theme.of(context).colorScheme.onSurfaceVariant),
    };
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        dense: true,
        leading: Icon(helpIcon, color: helpColor),
        title: Text(dataLabel(context.l10n, r.name)),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          tooltip: context.l10n.entryRemoveRelief,
          onPressed: () => setState(() => _relief.removeAt(index)),
        ),
        onTap: () => _editRelief(index: index),
      ),
    );
  }

  Future<void> _editRelief({int? index}) async {
    final result = await showDialog<ReliefEntry>(
      context: context,
      builder: (_) => _ReliefEditDialog(
        vocab: _reliefVocab,
        taken: [
          for (var i = 0; i < _relief.length; i++)
            if (i != index) _relief[i].name,
        ],
        initial: index == null ? null : _relief[index],
      ),
    );
    if (result == null || !mounted) return;
    if (!_reliefVocab.contains(result.name)) {
      await widget.repo.addVocab(VocabKind.relief, result.name);
      if (!mounted) return;
      setState(() => _reliefVocab = [..._reliefVocab, result.name]);
    }
    setState(() {
      if (index == null) {
        _relief.add(result);
      } else {
        _relief[index] = result;
      }
    });
  }

  Widget _enrichmentCard() {
    final d = _derived;
    final l = context.l10n;
    if (d == null) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.hourglass_empty),
          title: Text(l.entryEnrichmentPending),
          subtitle: Text(l.entryEnrichmentPendingBody),
        ),
      );
    }
    final fmt = Formats.of(context);
    // Round for display. The stored values carry full double precision — daylight comes from the
    // NOAA sun math (14.81900883878691 h) and the pressure deltas are a subtraction of two
    // readings, so they arrive with float artefacts (-6.199999999999932 hPa). Reported by an
    // F-Droid tester. Export (JSON/CSV) deliberately keeps full precision; only the display rounds.
    String? f(num? v, String unit, {int decimals = 1, bool signed = false}) {
      if (v == null) return null;
      // No grouping: "1012.3 hPa", not "1,012.3 hPa".
      final s = (NumberFormat.decimalPatternDigits(locale: fmt.locale, decimalDigits: decimals)
            ..turnOffGrouping())
          .format(v);
      return '${signed && v > 0 ? '+' : ''}$s$unit';
    }

    String? label(String? v) => v == null ? null : dataLabel(l, v);

    final rows = <String, String?>{
      l.entryEnrichSeason: label(d.season),
      l.entryEnrichTimeOfDay: label(d.timeOfDayBucket),
      l.entryEnrichDaylight: d.daylightHours == null
          ? null
          : l.dataHours(fmt.decimal(d.daylightHours!, 1)),
      l.entryEnrichMoon: label(d.moonPhase),
      l.entryEnrichTemp: f(d.tempC, ' °C'),
      l.entryEnrichHumidity: f(d.humidityPct, ' %', decimals: 0),
      l.entryEnrichPressure: f(d.pressureHpa, ' hPa'),
      // A change value reads ambiguously without an explicit sign.
      l.entryEnrichPressureDelta: f(d.pressureDelta24h, ' hPa', signed: true),
      l.entryEnrichAqi: d.aqi == null ? null : fmt.integer(d.aqi!),
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.entryEnrichment, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final entry in rows.entries)
              if (entry.value != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [Text(entry.key), Text(entry.value!)],
                  ),
                ),
            // Weather rows absent by choice (opt-out), not by failure — say which it is.
            if (!_weatherEnrichmentOn &&
                d.tempC == null &&
                d.pressureHpa == null &&
                d.humidityPct == null &&
                d.aqi == null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l.entryWeatherOff,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (d.enrichError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                // Stored English; the one hint users act on is translated, other errors are
                // technical detail.
                child: Text(d.enrichError == kEnrichNoLocation ? l.entryEnrichNoLocation : d.enrichError!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Headache?" Yes / No / Not sure (backlog #26), shared by Event Detail and Quick Log.
class HeadacheSelector extends StatelessWidget {
  final bool? value;
  final ValueChanged<bool?> onChanged;
  const HeadacheSelector({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SegmentedButton<int>(
      segments: [
        ButtonSegment(value: 1, label: Text(l.commonYes)),
        ButtonSegment(value: 0, label: Text(l.commonNo)),
        ButtonSegment(value: -1, label: Text(l.entryHeadacheNotSure)),
      ],
      selected: {value == null ? -1 : (value! ? 1 : 0)},
      onSelectionChanged: (s) {
        final v = s.first;
        onChanged(v == -1 ? null : v == 1);
      },
    );
  }
}

/// Add/edit a single medication: name (chosen from vocab or typed free), optional dose, optional
/// time, and a tri-state "helped?". Returns the built [MedEntry] via Navigator.pop, or null on cancel.
class _MedEditDialog extends StatefulWidget {
  final List<String> vocab;
  final MedEntry? initial;

  /// The event's start day, used to anchor a picked time-of-day to a concrete date.
  final DateTime eventDay;

  /// The last day a dose can be on. Later than [eventDay] for a multi-day entry, and then the
  /// time picker asks for the day first, so each dose counts on the day it was taken (#18).
  final DateTime lastDay;

  const _MedEditDialog({
    required this.vocab,
    required this.initial,
    required this.eventDay,
    required this.lastDay,
  });

  @override
  State<_MedEditDialog> createState() => _MedEditDialogState();
}

class _MedEditDialogState extends State<_MedEditDialog> {
  late final TextEditingController _name;
  late final TextEditingController _dose;
  TimeOfDay? _time;
  late DateTime _day;
  bool? _helped;

  DateTime get _firstDay =>
      DateTime(widget.eventDay.year, widget.eventDay.month, widget.eventDay.day);
  bool get _multiDay => widget.lastDay.isAfter(_firstDay);

  @override
  void initState() {
    super.initState();
    final m = widget.initial;
    _name = TextEditingController(text: m?.name ?? '');
    _dose = TextEditingController(text: m?.dose ?? '');
    _helped = m?.helped;
    _day = _firstDay;
    final iso = m?.time;
    if (iso != null) {
      final dt = DateTime.tryParse(iso);
      if (dt != null) {
        final local = dt.toLocal();
        _time = TimeOfDay.fromDateTime(local);
        _day = DateTime(local.year, local.month, local.day);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _dose.dispose();
    super.dispose();
  }

  /// Combine the picked time-of-day with its day (the event's date unless another was picked),
  /// return as an ISO-8601 UTC string.
  String? _isoTime() {
    if (_time == null) return null;
    final d = _day;
    return DateTime(d.year, d.month, d.day, _time!.hour, _time!.minute)
        .toUtc()
        .toIso8601String();
  }

  Future<void> _pickTime() async {
    var day = _day;
    if (_multiDay) {
      final picked = await showDatePicker(
        context: context,
        // Clamped: the entry's dates may have moved since this dose was saved.
        initialDate: day.isBefore(_firstDay)
            ? _firstDay
            : day.isAfter(widget.lastDay)
                ? widget.lastDay
                : day,
        firstDate: _firstDay,
        lastDate: widget.lastDay,
        helpText: context.l10n.entryDayTaken,
      );
      if (picked == null || !mounted) return;
      day = picked;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() {
        _day = day;
        _time = time;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.initial == null ? l.entryAddMedication : l.entryEditMedication),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name: free text, with previously-used meds as autocomplete suggestions.
              Autocomplete<String>(
                initialValue: TextEditingValue(text: _name.text),
                optionsBuilder: (value) {
                  final q = value.text.trim().toLowerCase();
                  if (q.isEmpty) return widget.vocab;
                  return widget.vocab
                      .where((v) => v.toLowerCase().contains(q));
                },
                onSelected: (v) => _name.text = v,
                fieldViewBuilder: (context, controller, focusNode, _) {
                  // Keep our _name in sync with the internal Autocomplete controller.
                  controller.text = _name.text;
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: widget.initial == null,
                    decoration: InputDecoration(
                        labelText: l.entryMedName, border: const OutlineInputBorder()),
                    onChanged: (v) => _name.text = v,
                  );
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _dose,
                decoration: InputDecoration(
                    labelText: l.entryDose,
                    hintText: l.entryDoseHint,
                    border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule),
                title: Text(l.entryTimeTaken),
                subtitle: Text(_time == null
                    ? l.commonNotSet
                    : _multiDay
                        ? l.entryDoseDayTime(
                            Formats.of(context).dayMonthWeekday(_day), _time!.format(context))
                        : _time!.format(context)),
                trailing: _time == null
                    ? const Icon(Icons.edit_outlined)
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: l.entryClearTime,
                        onPressed: () => setState(() => _time = null),
                      ),
                onTap: _pickTime,
              ),
              const SizedBox(height: 8),
              Text(l.entryHelped),
              const SizedBox(height: 4),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 1, label: Text(l.commonYes)),
                  ButtonSegment(value: 0, label: Text(l.commonNo)),
                  ButtonSegment(value: -1, label: Text(l.commonUnknown)),
                ],
                selected: {_helped == null ? -1 : (_helped! ? 1 : 0)},
                onSelectionChanged: (s) => setState(() {
                  final v = s.first;
                  _helped = v == -1 ? null : v == 1;
                }),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        FilledButton(
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            final dose = _dose.text.trim();
            Navigator.pop(
              context,
              MedEntry(
                name: name,
                dose: dose.isEmpty ? null : dose,
                time: _isoTime(),
                helped: _helped,
              ),
            );
          },
          child: Text(MaterialLocalizations.of(context).saveButtonLabel),
        ),
      ],
    );
  }
}

/// Add/edit one relief method: a name (chosen from the `relief` vocab or typed) and "helped?".
class _ReliefEditDialog extends StatefulWidget {
  final List<String> vocab;

  /// Names already on this entry, left out of the suggestions.
  final List<String> taken;
  final ReliefEntry? initial;

  const _ReliefEditDialog({required this.vocab, required this.taken, required this.initial});

  @override
  State<_ReliefEditDialog> createState() => _ReliefEditDialogState();
}

class _ReliefEditDialogState extends State<_ReliefEditDialog> {
  late final TextEditingController _name;
  bool? _helped;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _helped = widget.initial?.helped;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Defaults show in the app's language; the field starts with the name as displayed.
    final initial = widget.initial?.name;
    if (initial != null && _name.text.isEmpty) _name.text = dataLabel(context.l10n, initial);
  }

  /// The value to store for what's in the field: a vocabulary value when the text is how one is
  /// displayed (a translated default stays its English value), otherwise the text as typed.
  String _stored(String text) {
    final l = context.l10n;
    final initial = widget.initial?.name;
    if (initial != null && dataLabel(l, initial) == text) return initial;
    for (final v in widget.vocab) {
      if (dataLabel(l, v) == text) return v;
    }
    return text;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = widget.vocab.where((v) => !widget.taken.contains(v)).toList();
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.initial == null ? l.entryAddRelief : l.entryEditRelief),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _name,
                autofocus: widget.initial == null,
                decoration: InputDecoration(
                    labelText: l.entryReliefQuestion,
                    hintText: l.entryReliefHint,
                    border: const OutlineInputBorder()),
                onChanged: (_) => setState(() {}),
              ),
              if (suggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final v in suggestions)
                      ChoiceChip(
                        label: Text(dataLabel(l, v)),
                        selected: _name.text.trim() == dataLabel(l, v),
                        onSelected: (_) => setState(() => _name.text = dataLabel(l, v)),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Text(l.entryHelped),
              const SizedBox(height: 4),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 1, label: Text(l.commonYes)),
                  ButtonSegment(value: 0, label: Text(l.commonNo)),
                  ButtonSegment(value: -1, label: Text(l.commonUnknown)),
                ],
                selected: {_helped == null ? -1 : (_helped! ? 1 : 0)},
                onSelectionChanged: (s) => setState(() {
                  final v = s.first;
                  _helped = v == -1 ? null : v == 1;
                }),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel)),
        FilledButton(
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(context, ReliefEntry(name: _stored(name), helped: _helped));
          },
          child: Text(MaterialLocalizations.of(context).saveButtonLabel),
        ),
      ],
    );
  }
}
