import 'dart:convert';
import 'dart:io';

import 'package:json_schema_builder/json_schema_builder.dart';
import 'package:test/test.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_week.dart';
import 'package:workbook_generator_core/domain/meeting_week/ministry.dart';
import 'package:workbook_generator_core/input/yaml/workbook_parser.dart';
import 'package:workbook_generator_core/input/yaml/yaml_decoder.dart';

void main() {
  late Schema schema;

  setUpAll(() {
    final schemaJson = jsonDecode(
      File('../../data/workbook_schema.json').readAsStringSync(),
    );
    schema = Schema.fromMap(schemaJson as Map<String, Object?>);
  });

  test('schema and parser accept the proposed v2 fixture', () async {
    final source = File(
      '../../data/workbook_examples.proposed.v2.yaml',
    ).readAsStringSync();

    await _expectSchemaAndParserAccept(schema, source);
    final parsed = await parseWorkbook(source);
    final regular = parsed.ok!.meetingWeeks.first as RegularMeetingWeek;
    final parts = regular.applyYourselfToMinistry.parts;
    expect(parts.map((part) => part.format), [
      MinistryFormat.demonstration,
      MinistryFormat.consideration,
      MinistryFormat.discourse,
    ]);
    expect(
      parts.first.assignedTo,
      isA<DemonstrationMinistryParticipants>(),
    );
    expect(
      parts.elementAt(1).assignedTo,
      isA<ConsiderationMinistryParticipants>(),
    );
    expect(
      parts.elementAt(2).assignedTo,
      isA<DiscourseMinistryParticipants>(),
    );
  });

  test('schema and parser accept the January 2027 edge fixture', () async {
    final source = File(
      'test/input/yaml/fixtures/january_2027_edge.yaml',
    ).readAsStringSync();

    await _expectSchemaAndParserAccept(schema, source);
    final parsed = await parseWorkbook(source);
    final meeting = parsed.ok!.meetingWeeks.single as RegularMeetingWeek;
    final part = meeting.applyYourselfToMinistry.parts.single;
    expect(part.sourceMaterial?.reference, 'lesson 20 introduction and point 1');
    expect(
      part.instructions,
      'Apply material from Love People—Make Disciples lesson 11 point 3.',
    );
    expect(part.counselLesson, isNull);
  });

  test('schema and parser reject an invalid ministry enum', () async {
    const source = '''
- meeting_type: no_meeting
  week_of: "2027-02-01"
  reason: other
- meeting_type: regular
  week_of: "2027-02-08"
  bible_reading: "Bible"
  chairman: "Chairman"
  songs: {opening: "1", middle: "2", closing: "3"}
  prayers: {opening: "Brother", closing: "Brother"}
  treasures:
    speech: {title: "Speech", duration: "10:00", speaker: "Speaker"}
    spiritual_gems: {duration: "10:00", presenter: "Presenter"}
    bible_reading: {duration: "4:00", student: "Student"}
  ministry:
    - title: "Invalid"
      duration: "5:00"
      kind: invalid_kind
      format: discourse
      assigned_to: {student: "Student"}
      counsel_lesson: null
  christian_life:
    parts:
      - title: "Part"
        duration: "15:00"
        format: talk
        presenter: "Presenter"
    congregation_bible_study:
      title: "Study"
      duration: "30:00"
      conductor: "Conductor"
      reader: "Reader"
''';

    await _expectSchemaAndParserReject(schema, source);
  });

  test('schema and parser reject a missing required field', () async {
    const source = '''
- meeting_type: regular
  week_of: "2027-02-01"
  bible_reading: "Bible"
  songs: {opening: "1", middle: "2", closing: "3"}
  prayers: {opening: "Brother", closing: "Brother"}
  treasures:
    speech: {title: "Speech", duration: "10:00", speaker: "Speaker"}
    spiritual_gems: {duration: "10:00", presenter: "Presenter"}
    bible_reading: {duration: "4:00", student: "Student"}
  ministry:
    - title: "Consideration"
      duration: "5:00"
      kind: what_would_you_say
      format: consideration
      assigned_to: {presenter: "Presenter"}
  christian_life:
    parts:
      - title: "Part"
        duration: "15:00"
        format: talk
        presenter: "Presenter"
    congregation_bible_study:
      title: "Study"
      duration: "30:00"
      conductor: "Conductor"
      reader: "Reader"
''';

    await _expectSchemaAndParserReject(schema, source);
  });

  test('schema and parser reject invalid participant combinations', () async {
    const source = '''
- meeting_type: regular
  week_of: "2027-02-01"
  bible_reading: "Bible"
  chairman: "Chairman"
  songs: {opening: "1", middle: "2", closing: "3"}
  prayers: {opening: "Brother", closing: "Brother"}
  treasures:
    speech: {title: "Speech", duration: "10:00", speaker: "Speaker"}
    spiritual_gems: {duration: "10:00", presenter: "Presenter"}
    bible_reading: {duration: "4:00", student: "Student"}
  ministry:
    - title: "Invalid"
      duration: "5:00"
      kind: discourse
      format: discourse
      assigned_to: {presenter: "Presenter"}
      counsel_lesson: null
  christian_life:
    parts:
      - title: "Part"
        duration: "15:00"
        format: talk
        presenter: "Presenter"
    congregation_bible_study:
      title: "Study"
      duration: "30:00"
      conductor: "Conductor"
      reader: "Reader"
''';

    await _expectSchemaAndParserReject(schema, source);
  });

  test('parser rejects Tuesday while schema accepts date format', () async {
    const source = '''
- meeting_type: no_meeting
  week_of: "2027-02-02"
  reason: other
''';

    final decoded = await const YamlDecoder().decode(source);
    final schemaErrors = await schema.validate(
      decoded.ok!.single,
      strictFormat: true,
    );
    expect(schemaErrors, isEmpty, reason: '$schemaErrors');

    final parsed = await parseWorkbook(source);
    expect(parsed.isErr, isTrue);
    expect(parsed.err.toString(), contains('must be a Monday'));
  });

  test('schema and parser reject an invalid date format', () async {
    const source = '''
- meeting_type: no_meeting
  week_of: "2027/02/01"
  reason: other
''';

    await _expectSchemaAndParserReject(schema, source);
  });

  test('parser rejects duplicate weeks with a structured path', () async {
    const source = '''
- meeting_type: no_meeting
  week_of: "2027-02-01"
  reason: other
- meeting_type: no_meeting
  week_of: "2027-02-01"
  reason: other
''';

    final parsed = await parseWorkbook(source);
    expect(parsed.isErr, isTrue);
    expect(parsed.err.toString(), startsWith('weeks:'));
    expect(parsed.err.toString(), contains('Duplicate meeting week'));
  });
}

Future<void> _expectSchemaAndParserAccept(
  Schema schema,
  String source,
) async {
  final decoded = await const YamlDecoder().decode(source);
  expect(decoded.isErr, isFalse, reason: '${decoded.err}');
  final schemaErrors = await schema.validate(
    decoded.ok!.single,
    strictFormat: true,
  );
  expect(schemaErrors, isEmpty, reason: '$schemaErrors');
  final parsed = await parseWorkbook(source);
  expect(parsed.isErr, isFalse, reason: '${parsed.err}');
}

Future<void> _expectSchemaAndParserReject(
  Schema schema,
  String source,
) async {
  final decoded = await const YamlDecoder().decode(source);
  expect(decoded.isErr, isFalse, reason: '${decoded.err}');
  final schemaErrors = await schema.validate(
    decoded.ok!.single,
    strictFormat: true,
  );
  expect(schemaErrors, isNotEmpty);
  final parsed = await parseWorkbook(source);
  expect(parsed.isErr, isTrue);
}
