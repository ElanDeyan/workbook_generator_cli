import 'package:test/test.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_week.dart';

void main() {
  test('parses current-schema regular meeting', () {
    final result = MeetingWeek.fromMap(_validRegularMap());

    expect(result.isErr, isFalse, reason: '${result.err}');
    final meeting = result.ok! as RegularMeetingWeek;
    expect(meeting.prayers.closing?.self, 'Closing Brother');
    expect(meeting.applyYourselfToMinistry.parts, hasLength(1));
    expect(
      meeting.treasuresFromGodsWord.speech.speaker.self,
      'Treasures Speaker',
    );
    expect(meeting.christianLife.congregationBibleStudy.reader.self, 'Reader');
  });

  test('rejects a week_of value that is not Monday', () {
    final map = _validRegularMap()..['week_of'] = '2027-02-02';

    final result = MeetingWeek.fromMap(map);

    expect(result.isErr, isTrue);
    expect(result.err.toString(), contains('must be a Monday'));
  });
}

Map<String, Object?> _validRegularMap() => {
  'meeting_type': 'regular',
  'week_of': '2027-02-01',
  'bible_reading': 'JEREMIAS 26-27',
  'chairman': 'Chairman',
  'songs': {'opening': 'Song 1', 'middle': 'Song 2', 'closing': 'Song 3'},
  'prayers': {'opening': 'Opening Brother', 'closing': 'Closing Brother'},
  'treasures': {
    'speech': {
      'title': 'Treasures Speech',
      'duration': '10:00',
      'speaker': 'Treasures Speaker',
    },
    'spiritual_gems': {'duration': '10:00', 'presenter': 'Gems Presenter'},
    'bible_reading': {'duration': '4:00', 'student': 'Bible Reader'},
  },
  'ministry': [
    {
      'title': 'Consideration',
      'duration': '15:00',
      'kind': 'what_would_you_say',
      'format': 'consideration',
      'assigned_to': {'presenter': 'Presenter'},
      'instructions': 'Use the workbook',
    },
  ],
  'christian_life': {
    'parts': [
      {
        'title': 'Christian Life Part',
        'duration': '15:00',
        'format': 'talk',
        'presenter': 'Presenter',
      },
    ],
    'congregation_bible_study': {
      'title': 'Congregation Bible Study',
      'duration': '30:00',
      'conductor': 'Conductor',
      'reader': 'Reader',
    },
  },
  'workbook_url': 'https://www.jw.org/pt/',
};
