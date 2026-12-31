import 'package:test/test.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_week.dart';

void main() {
  group('OverseerVisitMeetingWeek.fromMap', () {
    test('parses current schema with optional closing prayer', () {
      final result = MeetingWeek.fromMap(_validVisitMap());

      expect(result.isErr, isFalse, reason: '${result.err}');
      final meeting = result.ok! as OverseerVisitMeetingWeek;
      expect(meeting.prayers.closing, isNull);
      expect(meeting.initialComments.duration.inMinutes, 1);
      expect(meeting.finalComments.duration.inMinutes, 3);
      expect(
        meeting.christianLife.circuitOverseerTalk.speaker.self,
        'Circuit Overseer',
      );
      expect(meeting.treasuresFromGodsWord.schemaSpeech?.speaker.self,
          'Treasures Speaker');
      expect(meeting.applyYourselfToMinistry.schemaAssignments, hasLength(1));
    });

    test('parses current schema with closing prayer', () {
      final map = _validVisitMap();
      (map['prayers'] as Map<String, Object?>)['closing'] = 'Closing Brother';

      final result = MeetingWeek.fromMap(map);

      expect(result.isErr, isFalse, reason: '${result.err}');
      final meeting = result.ok! as OverseerVisitMeetingWeek;
      expect(meeting.prayers.closing?.self, 'Closing Brother');
    });

    test('rejects auxiliary room during a visit', () {
      final map = _validVisitMap();
      (((map['ministry'] as List<Object?>)[0]
              as Map<String, Object?>)['auxiliary_room'] =
          'Additional Room');

      expect(MeetingWeek.fromMap(map).isErr, isTrue);
    });

    test('rejects old initial_comments key', () {
      final map = _validVisitMap();
      map['initial_comments'] = {
        'who': 'Chairman',
        'title': 'Comments',
        'duration': '1:00',
      };

      expect(MeetingWeek.fromMap(map).isErr, isTrue);
    });

    test('rejects old list-shaped songs', () {
      final map = _validVisitMap();
      map['songs'] = ['Song 1', 'Song 2', 'Song 3'];

      expect(MeetingWeek.fromMap(map).isErr, isTrue);
    });
  });
}

Map<String, Object?> _validVisitMap() => {
      'meeting_type': 'circuit_overseer_visit',
      'week_of': '2027-02-01',
      'bible_reading': 'JEREMIAS 26-27',
      'chairman': 'Chairman',
      'songs': {
        'opening': 'Song 1',
        'middle': 'Song 2',
        'closing': 'Song chosen by circuit overseer',
      },
      'prayers': {'opening': 'Opening Brother'},
      'treasures': {
        'speech': {
          'title': 'Treasures Speech',
          'duration': '10:00',
          'speaker': 'Treasures Speaker',
        },
        'spiritual_gems': {
          'duration': '10:00',
          'presenter': 'Gems Presenter',
        },
        'bible_reading': {
          'duration': '4:00',
          'student': 'Bible Reader',
        },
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
        'circuit_overseer_talk': {
          'title': 'Service Talk',
          'duration': '30:00',
          'speaker': 'Circuit Overseer',
        },
      },
      'workbook_url': 'https://www.jw.org/pt/',
    };
