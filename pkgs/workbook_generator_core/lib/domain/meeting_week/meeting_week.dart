import 'package:dey_dev_utils/result.dart';
import 'package:dey_dev_utils/scope.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:workbook_generator_core/domain/meeting_week/assignments/assignment.dart';
import 'package:workbook_generator_core/domain/meeting_week/christian_life.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_kind.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_prayers.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_songs.dart';
import 'package:workbook_generator_core/domain/meeting_week/ministry.dart';
import 'package:workbook_generator_core/domain/meeting_week/treasures.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';
import 'package:workbook_generator_core/protocols/assigns.dart';
import 'package:workbook_generator_core/protocols/shareable_text.dart';
import 'package:workbook_generator_core/utils/rich_text_utils.dart';

part 'no_meeting_week.dart';
part 'overseer_visit_meeting_week.dart';
part 'programmed_meeting_week.dart';
part 'regular_meeting_week.dart';

final weekOfPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

sealed class MeetingWeek implements ShareableText, Assigns {
  MeetingWeek({
    required this.workbookLink,
    required this.weekOf,
  }) {
    if (weekOf.weekday != DateTime.monday) {
      throw ArgumentError.value(
        weekOf,
        'weekOf',
        'Meeting week must be a Monday.',
      );
    }
  }

  final Uri? workbookLink;
  final tz.TZDateTime weekOf;
  String get weeksMonday =>
      '${weekOf.year.toString().padLeft(4, '0')}-'
      '${weekOf.month.toString().padLeft(2, '0')}-'
      '${weekOf.day.toString().padLeft(2, '0')}';

  String? get bibleReading;

  bool get hasMeeting;

  MeetingKind get kind => switch (this) {
    NoMeetingWeek() => .specialEvent,
    final ProgrammedMeetingWeek programmedMeetingWeek =>
      switch (programmedMeetingWeek) {
        RegularMeetingWeek() => .normal,
        OverseerVisitMeetingWeek() => .visit,
      },
  };

  static Result<MeetingWeek, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap case {'meeting_type': 'regular'}) {
      return RegularMeetingWeek.fromMap(dartMap);
    } else if (dartMap case {'meeting_type': 'circuit_overseer_visit'}) {
      return OverseerVisitMeetingWeek.fromMap(dartMap);
    } else if (dartMap case {'meeting_type': 'no_meeting'}) {
      return NoMeetingWeek.fromMap(dartMap);
    } else {
      return .err(
        const .new(
          'Map does not contain a valid "meeting_type" key for MeetingWeek.',
        ),
        .current,
      );
    }

  }

  static Result<tz.TZDateTime, FormatException> parseWeekOf(
    String value,
  ) {
    if (!weekOfPattern.hasMatch(value)) {
      return .err(
        FormatException('Invalid week_of format: $value'),
        .current,
      );
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) {
      return .err(
        FormatException('Invalid week_of value: $value'),
        .current,
      );
    }
    final weekOf = tz.TZDateTime.from(parsed, tz.UTC);
    if (weekOf.weekday != DateTime.monday) {
      return .err(
        FormatException('week_of must be a Monday: $value'),
        .current,
      );
    }
    return .ok(weekOf);
  }
}
