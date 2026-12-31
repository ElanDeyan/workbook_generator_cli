import 'package:test/test.dart';
import 'package:workbook_generator_core/domain/meeting_week/christian_life.dart';

void main() {
  group('ChristianLife.fromMap', () {
    test('parses a regular schema map', () {
      final result = ChristianLife.fromMap({
        'parts': [
          {
            'title': 'Local Needs',
            'duration': '10:00',
            'format': 'talk',
            'presenter': 'Elder',
            'kind': 'local_needs',
          },
          {
            'title': 'Interview',
            'duration': '5:00',
            'format': 'interview',
            'presenter': 'Interviewer',
            'interviewees': ['Interviewee'],
          },
        ],
        'congregation_bible_study': {
          'title': 'Congregation Bible Study',
          'duration': '30:00',
          'conductor': 'Conductor',
          'reader': 'Reader',
          'material': 'Assigned book',
        },
      });

      expect(result.isOk, isTrue);
      final life = result.ok! as RegularChristianLife;
      expect(life.parts, hasLength(2));
      expect(life.parts.first.format, ChristianLifeFormat.talk);
      expect(life.parts.first.kind, ChristianLifeKind.localNeeds);
      expect(life.parts.last.interviewees.single.self, 'Interviewee');
      expect(life.congregationBibleStudy.material, 'Assigned book');
    });

    test('parses a circuit overseer visit schema map', () {
      final result = ChristianLife.fromMap({
        'parts': [
          {
            'title': 'Consideration',
            'duration': '15:00',
            'format': 'consideration',
            'presenter': 'Presenter',
            'notes': 'Use the example',
          },
        ],
        'circuit_overseer_talk': {
          'title': 'Service Talk',
          'duration': '30:00',
          'speaker': 'Circuit Overseer',
        },
      });

      expect(result.isOk, isTrue);
      final life = result.ok! as OverseerVisitChristianLife;
      expect(life.parts.single.notes, 'Use the example');
      expect(life.circuitOverseerTalk.speaker.self, 'Circuit Overseer');
    });

    test('rejects interviewees on non-interview formats', () {
      final result = ChristianLife.fromMap({
        'parts': [
          {
            'title': 'Video',
            'duration': '15:00',
            'format': 'video',
            'presenter': 'Presenter',
            'interviewees': ['Unexpected'],
          },
        ],
        'congregation_bible_study': {
          'title': 'Study',
          'duration': '30:00',
          'conductor': 'Conductor',
          'reader': 'Reader',
        },
      });

      expect(result.isErr, isTrue);
    });

    test('rejects old schema keys', () {
      final result = ChristianLife.fromMap({
        'parts': [
          {
            'title': 'Part',
            'duration': '15:00',
            'format': 'talk',
            'presenter': 'Presenter',
          },
        ],
        'congregation_study': {
          'title': 'Study',
          'duration': '30:00',
          'conductor': 'Conductor',
          'reader': 'Reader',
        },
      });

      expect(result.isErr, isTrue);
    });
  });
}
