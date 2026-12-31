part of 'meeting_week.dart';

final class NoMeetingWeek({
  required super.weekOf,
  required super.workbookLink,
  required final NoMeetingReason reason,
  @override final String? bibleReading,
  final String? notes,
}) extends MeetingWeek {
  @override
  bool get hasMeeting => false;

  @override
  List<Assignment> get assignments => [];

  @override
  String toShareableText({RichTextKind richTextKind = .none}) {
    final buffer = StringBuffer()
      ..writeln('Semana de $weeksMonday'.applyBoldBy(richTextKind))
      ..writeln();

    if (bibleReading != null) {
      buffer
        ..writeln(bibleReading?.applyBoldBy(richTextKind))
        ..writeln();
    }

    buffer
      ..writeln(reason.schemaValue.applyBoldBy(richTextKind))
      ..writeln();

    if (notes != null) {
      buffer
        ..writeln(notes?.applyBoldBy(richTextKind))
        ..writeln();
    }

    if (workbookLink != null) {
      buffer
        ..writeln('Link: ${workbookLink.toString().applyBoldBy(richTextKind)}')
        ..writeln();
    }
    return buffer.toString();
  }

  @override
  String toString() {
    return 'NoMeetingWeek(weekOf: $weekOf, bibleReading: $bibleReading, '
        'reason: $reason, notes: $notes, link: $workbookLink)';
  }

  static Result<NoMeetingWeek, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    const allowedKeys = {
      'meeting_type',
      'week_of',
      'reason',
      'bible_reading',
      'notes',
      'workbook_url',
    };
    if (dartMap.keys.any((key) => !allowedKeys.contains(key))) {
      return .err(
        const .new('NoMeetingWeek contains unsupported keys.'),
        .current,
      );
    }
    if (dartMap
        case {
          'meeting_type': 'no_meeting',
          'week_of': final String weekOfString,
          'reason': final String reasonString,
        }
        when weekOfPattern.hasMatch(weekOfString)) {
      final weekOfResult = MeetingWeek.parseWeekOf(weekOfString);
      if (weekOfResult.isErr) {
        return .err(
          weekOfResult.err!,
          .current,
        );
      }
      final weekOf = weekOfResult.ok!;

      final reason = NoMeetingReason.tryParse(reasonString);
      if (reason == null) {
        return .err(
          const .new('NoMeetingWeek contains invalid reason value.'),
          .current,
        );
      }

      final bibleReading = dartMap['bible_reading'];
      if (bibleReading is! String?) {
        return .err(
          const .new('NoMeetingWeek contains invalid bible_reading value.'),
          .current,
        );
      }

      final notes = dartMap['notes'];
      if (notes is! String?) {
        return .err(
          const .new('NoMeetingWeek contains invalid notes value.'),
          .current,
        );
      }

      final linkString = dartMap['workbook_url'];
      if (linkString is! String?) {
        return .err(
          const .new('NoMeetingWeek contains invalid workbook_url value.'),
          .current,
        );
      }

      final link = linkString == null ? null : Uri.tryParse(linkString);
      if (linkString != null && (link == null)) {
        return .err(
          const .new('NoMeetingWeek contains invalid workbook_url value.'),
          .current,
        );
      }

      return .ok(
        .new(
          weekOf: weekOf,
          bibleReading: bibleReading,
          reason: reason,
          notes: notes,
          workbookLink: link,
        ),
      );
    }

    return .err(
      const .new('Map does not contain required keys for NoMeetingWeek.'),
      .current,
    );
  }
}

enum NoMeetingReason(final String schemaValue) {
  assemblyOrConvention('assembly_or_convention'),
  memorialWeek('memorial_week'),
  other('other');

  static NoMeetingReason? tryParse(String value) => switch (value) {
    'assembly_or_convention' => .assemblyOrConvention,
    'memorial_week' => .memorialWeek,
    'other' => .other,
    _ => null,
  };

  @override
  String toString() => schemaValue;
}
