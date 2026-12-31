import 'package:test/test.dart';
import 'package:workbook_generator_core/input/yaml/workbook_parser.dart';

void main() {
  test('parses a valid workbook into a canonical Workbook', () async {
    final result = await parseWorkbook('''
- meeting_type: no_meeting
  week_of: "2027-02-01"
  reason: other
''');

    expect(result.isErr, isFalse, reason: '${result.err}');
    expect(result.ok!.meetingWeeks.single.weeksMonday, '2027-02-01');
  });

  test('returns a structured week path for an invalid meeting week', () async {
    final result = await parseWorkbook('''
- meeting_type: invalid
  week_of: "2027-02-01"
''');

    expect(result.isErr, isTrue);
    expect(result.err.toString(), contains('weeks[0]:'));
  });

  test('rejects duplicate meeting weeks', () async {
    final result = await parseWorkbook('''
- meeting_type: no_meeting
  week_of: "2027-02-01"
  reason: other
- meeting_type: no_meeting
  week_of: "2027-02-01"
  reason: other
''');

    expect(result.isErr, isTrue);
    expect(result.err.toString(), contains('weeks:'));
    expect(result.err.toString(), contains('Duplicate meeting week'));
  });

  test('rejects malformed YAML at source', () async {
    final result = await parseWorkbook('''
- meeting_type: no_meeting
  week_of: [
''');

    expect(result.isErr, isTrue);
    expect(result.err.toString(), startsWith('source:'));
  });

  test('rejects a valid date that is not Monday', () async {
    final result = await parseWorkbook('''
- meeting_type: no_meeting
  week_of: "2027-02-02"
  reason: other
''');

    expect(result.isErr, isTrue);
    expect(result.err.toString(), contains('must be a Monday'));
  });

  test('rejects empty YAML', () async {
    final result = await parseWorkbook('[]');

    expect(result.isErr, isTrue);
    expect(result.err.toString(), contains('weeks:'));
  });

  test('rejects unsupported no-meeting fields', () async {
    final result = await parseWorkbook('''
- meeting_type: no_meeting
  week_of: "2027-02-01"
  reason: other
  chairman: "Unexpected"
''');

    expect(result.isErr, isTrue);
    expect(result.err.toString(), contains('unsupported keys'));
  });
}
