import 'dart:collection';

import 'package:workbook_generator_core/domain/meeting_week/meeting_week.dart';

final class Workbook {
  Workbook({required Iterable<MeetingWeek> meetingWeeks})
    : meetingWeeks = _validatedMeetingWeeks(meetingWeeks);

  final UnmodifiableListView<MeetingWeek> meetingWeeks;
}

UnmodifiableListView<MeetingWeek> _validatedMeetingWeeks(
  Iterable<MeetingWeek> meetingWeeks,
) {
  final weeks = meetingWeeks.toList()
    ..sort(
      (a, b) =>
          a.weekOf.millisecondsSinceEpoch.compareTo(
            b.weekOf.millisecondsSinceEpoch,
          ),
    );
  final seenWeeks = <String>{};
  for (final week in weeks) {
    if (!seenWeeks.add(week.weeksMonday)) {
      throw ArgumentError.value(
        week.weeksMonday,
        'meetingWeeks',
        'Duplicate meeting week.',
      );
    }
  }
  return UnmodifiableListView(weeks);
}
