import 'dart:collection';

import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/meeting_week/assignments/assignment.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';

Err<T, FormatException> _err<T>(FormatException error) => Err(error, .current);

enum ChristianLifeFormat({required final String jsonValue}) {
  talk(jsonValue: 'talk'),
  consideration(jsonValue: 'consideration'),
  interview(jsonValue: 'interview'),
  video(jsonValue: 'video'),
  other(jsonValue: 'other');

  static Result<ChristianLifeFormat, FormatException> fromJsonValue(
    String value,
  ) {
    for (final format in values) {
      if (format.jsonValue == value) {
        return .ok(format);
      }
    }
    return _err(FormatException('Invalid ChristianLifeFormat: $value'));
  }
}

enum ChristianLifeKind({required final String jsonValue}) {
  localNeeds(jsonValue: 'local_needs');

  static Result<ChristianLifeKind, FormatException> fromJsonValue(
    String value,
  ) {
    for (final kind in values) {
      if (kind.jsonValue == value) {
        return .ok(kind);
      }
    }
    return _err(FormatException('Invalid ChristianLifeKind: $value'));
  }
}

Result<Duration, FormatException> _parseDuration(String value) {
  if (!RegExp(r'^[0-9]+:[0-5][0-9]$').hasMatch(value)) {
    return _err(const .new('Duration must be in the format "mm:ss".'));
  }
  final parts = value.split(':');
  if (parts.length != 2) {
    return _err(const .new('Duration must be in the format "mm:ss".'));
  }
  final minutes = int.tryParse(parts[0]);
  final seconds = int.tryParse(parts[1]);
  if (minutes == null || seconds == null || seconds > 59) {
    return _err(const .new('Duration must contain valid integers.'));
  }
  return .ok(Duration(minutes: minutes, seconds: seconds));
}

bool _isNonEmpty(String value) => value.trim().isNotEmpty;

final class const ChristianLifePart({
  required final String title,
  required final Duration duration,
  required final ChristianLifeFormat format,
  required final Name presenter,
  required final UnmodifiableListView<Name> interviewees,
  required final String? notes,
  required final ChristianLifeKind? kind,
}) {
  Name get name => presenter;

  @override
  String toString() {
    return 'ChristianLifePart(title: $title, duration: $duration, '
        'format: $format, presenter: $presenter, interviewees: $interviewees, '
        'notes: $notes, kind: $kind)';
  }

  static Result<ChristianLifePart, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap case {
      'title': final String title,
      'duration': final String durationString,
      'format': final String formatString,
      'presenter': final String presenterName,
    }) {
      if (!_isNonEmpty(title)) {
        return _err(const .new('Christian Life part title cannot be empty.'));
      }
      if (!_isNonEmpty(presenterName)) {
        return _err(const .new('Christian Life presenter cannot be empty.'));
      }

      final durationResult = _parseDuration(durationString);
      if (durationResult.isErr) {
        return _err(durationResult.err!);
      }
      final formatResult = ChristianLifeFormat.fromJsonValue(formatString);
      if (formatResult.isErr) {
        return _err(formatResult.err!);
      }
      final format = formatResult.ok!;

      final intervieweesValue = dartMap['interviewees'];
      final interviewees = <Name>[];
      if (format == .interview) {
        if (intervieweesValue is! List<Object?> ||
            intervieweesValue.isEmpty ||
            intervieweesValue.any((value) => value is! String)) {
          return _err(
            const .new(
              'Interview parts require a non-empty interviewees list.',
            ),
          );
        }
        for (final value in intervieweesValue.whereType<String>()) {
          if (!_isNonEmpty(value)) {
            return _err(const .new('Interviewee name cannot be empty.'));
          }
          interviewees.add(Name(value));
        }
      } else if (dartMap.containsKey('interviewees')) {
        return _err(
          const .new('Only interview parts may contain interviewees.'),
        );
      }

      final notesValue = dartMap['notes'];
      if (dartMap.containsKey('notes') &&
          (notesValue is! String || !_isNonEmpty(notesValue))) {
        return _err(const .new('Notes must be a non-empty string.'));
      }

      final kindValue = dartMap['kind'];
      ChristianLifeKind? kind;
      if (dartMap.containsKey('kind')) {
        if (kindValue is! String) {
          return _err(const .new('Kind must be a string.'));
        }
        final kindResult = ChristianLifeKind.fromJsonValue(kindValue);
        if (kindResult.isErr) {
          return _err(kindResult.err!);
        }
        kind = kindResult.ok!;
      }

      return .ok(
        .new(
          title: title,
          duration: durationResult.ok!,
          format: format,
          presenter: Name(presenterName),
          interviewees: UnmodifiableListView(interviewees),
          notes: notesValue is String ? notesValue : null,
          kind: kind,
        ),
      );
    }
    return _err(
      const .new(
        'Map does not contain required keys for a ChristianLifePart or has invalid types.',
      ),
    );
  }
}

sealed class const ChristianLife({
  required final UnmodifiableListView<ChristianLifePart> parts,
}) {
  UnmodifiableListView<ChristianLifePart> get initialParts =>
      UnmodifiableListView(parts);

  static Result<ChristianLife, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap.containsKey('circuit_overseer_talk')) {
      return OverseerVisitChristianLife.fromMap(dartMap);
    } else if (dartMap.containsKey('congregation_bible_study')) {
      return RegularChristianLife.fromMap(dartMap);
    } else {
      return _err(
        const .new(
          'Map does not contain required keys for any Christian Life type.',
        ),
      );
    }
  }
}

final class const CongregationStudy({
  required final String title,
  required final Duration duration,
  required final Name conductor,
  required final Name reader,
  required final String? material,
}) {
  @override
  String toString() {
    return 'CongregationStudy(title: $title, duration: $duration, '
        'conductor: $conductor, reader: $reader, material: $material)';
  }

  static Result<CongregationStudy, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap case {
      'title': final String title,
      'duration': final String durationString,
      'conductor': final String conductorName,
      'reader': final String readerName,
    }) {
      if (!_isNonEmpty(title) ||
          !_isNonEmpty(conductorName) ||
          !_isNonEmpty(readerName)) {
        return _err(const .new('Congregation study fields cannot be empty.'));
      }
      final durationResult = _parseDuration(durationString);
      if (durationResult.isErr) {
        return _err(durationResult.err!);
      }
      if (durationResult.ok! != const Duration(minutes: 30)) {
        return _err(const .new('Congregation study duration must be 30:00.'));
      }

      final materialValue = dartMap['material'];
      if (dartMap.containsKey('material') &&
          (materialValue is! String || !_isNonEmpty(materialValue))) {
        return _err(const .new('Material must be a non-empty string.'));
      }

      return .ok(
        .new(
          title: title,
          duration: durationResult.ok!,
          conductor: Name(conductorName),
          reader: Name(readerName),
          material: materialValue is String ? materialValue : null,
        ),
      );
    }
    return _err(
      const .new(
        'Map does not contain required keys for a CongregationStudy or has invalid types.',
      ),
    );
  }
}

final class const CircuitOverseerTalk({
  required final String title,
  required final Duration duration,
  required final Name speaker,
}) {
  @override
  String toString() {
    return 'CircuitOverseerTalk(title: $title, duration: $duration, '
        'speaker: $speaker)';
  }

  static Result<CircuitOverseerTalk, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap case {
      'title': final String title,
      'duration': final String durationString,
      'speaker': final String speakerName,
    }) {
      if (!_isNonEmpty(title) || !_isNonEmpty(speakerName)) {
        return _err(
          const .new('Circuit overseer talk fields cannot be empty.'),
        );
      }
      final durationResult = _parseDuration(durationString);
      if (durationResult.isErr) {
        return _err(durationResult.err!);
      }
      if (durationResult.ok! != const Duration(minutes: 30)) {
        return _err(
          const .new('Circuit overseer talk duration must be 30:00.'),
        );
      }
      return .ok(
        .new(
          title: title,
          duration: durationResult.ok!,
          speaker: Name(speakerName),
        ),
      );
    }
    return _err(
      const .new(
        'Map does not contain required keys for a CircuitOverseerTalk or has invalid types.',
      ),
    );
  }
}

Result<UnmodifiableListView<ChristianLifePart>, FormatException>
_parseInitialParts(List<Object?> values) {
  if (values.isEmpty || values.length > 2) {
    return _err(
      const .new('Christian Life parts must contain 1 or 2 entries.'),
    );
  }
  if (values.any((value) => value is! Map<String, Object?>)) {
    return _err(const .new('Christian Life parts must be objects.'));
  }

  final parts = <ChristianLifePart>[];
  for (final value in values.whereType<Map<String, Object?>>()) {
    final result = ChristianLifePart.fromMap(value);
    if (result.isErr) {
      return _err(result.err!);
    }
    parts.add(result.ok!);
  }
  if (parts.fold(Duration.zero, (total, part) => total + part.duration) !=
      const Duration(minutes: 15)) {
    return _err(
      const .new('Christian Life initial parts must total 15 minutes.'),
    );
  }
  return .ok(UnmodifiableListView(parts));
}

final class const OverseerVisitChristianLife({
  required super.parts,
  required final CircuitOverseerTalk circuitOverseerTalk,
}) extends ChristianLife {
  SinglePersonAssignment get overseerSpeech => SinglePersonAssignment(
    title: circuitOverseerTalk.title,
    duration: circuitOverseerTalk.duration,
    name: circuitOverseerTalk.speaker,
  );

  @override
  String toString() {
    return 'OverseerVisitChristianLife(parts: $parts, '
        'circuitOverseerTalk: $circuitOverseerTalk)';
  }

  static Result<OverseerVisitChristianLife, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap case {
      'parts': final List<Object?> initialPartsList,
      'circuit_overseer_talk': final Map<String, Object?> talkMap,
    }) {
      final partsResult = _parseInitialParts(initialPartsList);
      if (partsResult.isErr) {
        return _err(partsResult.err!);
      }
      final talkResult = CircuitOverseerTalk.fromMap(talkMap);
      if (talkResult.isErr) {
        return _err(talkResult.err!);
      }
      return .ok(
        .new(parts: partsResult.ok!, circuitOverseerTalk: talkResult.ok!),
      );
    }
    return _err(
      const .new(
        'Map does not contain required keys for an OverseerVisitChristianLife or has invalid types.',
      ),
    );
  }
}

final class const RegularChristianLife({
  required super.parts,
  required final CongregationStudy congregationBibleStudy,
}) extends ChristianLife {
  CongregationStudy get congregationStudy => congregationBibleStudy;

  @override
  String toString() {
    return 'RegularChristianLife(parts: $parts, '
        'congregationBibleStudy: $congregationBibleStudy)';
  }

  static Result<RegularChristianLife, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap case {
      'parts': final List<Object?> initialPartsList,
      'congregation_bible_study': final Map<String, Object?> studyMap,
    }) {
      final partsResult = _parseInitialParts(initialPartsList);
      if (partsResult.isErr) {
        return _err(partsResult.err!);
      }
      final studyResult = CongregationStudy.fromMap(studyMap);
      if (studyResult.isErr) {
        return _err(studyResult.err!);
      }
      return .ok(
        .new(parts: partsResult.ok!, congregationBibleStudy: studyResult.ok!),
      );
    }
    return _err(
      const .new(
        'Map does not contain required keys for a RegularChristianLife or has invalid types.',
      ),
    );
  }
}
