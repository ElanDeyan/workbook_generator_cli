import 'package:test/test.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_week.dart';
import 'package:workbook_generator_core/domain/meeting_week/workbook.dart';

void main() {
  test('orders meeting weeks by week_of', () {
    final later = _parseNoMeetingWeek('2027-02-08');
    final earlier = _parseNoMeetingWeek('2027-02-01');

    final workbook = Workbook(meetingWeeks: [later, earlier]);

    expect(workbook.meetingWeeks.map((week) => week.weeksMonday), [
      '2027-02-01',
      '2027-02-08',
    ]);
  });

  test('rejects duplicate meeting weeks', () {
    final first = _parseNoMeetingWeek('2027-02-01');
    final duplicate = _parseNoMeetingWeek('2027-02-01');

    expect(
      () => Workbook(meetingWeeks: [first, duplicate]),
      throwsArgumentError,
    );
  });

  test('returns an unmodifiable meeting week collection', () {
    final week = _parseNoMeetingWeek('2027-02-01');
    final workbook = Workbook(meetingWeeks: [week]);

    expect(() => workbook.meetingWeeks.clear(), throwsUnsupportedError);
  });
}

MeetingWeek _parseNoMeetingWeek(String weekOf) {
  final result = MeetingWeek.fromMap({
    'meeting_type': 'no_meeting',
    'week_of': weekOf,
    'reason': 'other',
  });
  expect(result.isErr, isFalse, reason: '${result.err}');
  return result.ok!;
}
