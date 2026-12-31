import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:test/test.dart';
import 'package:workbook_generator_cli/commands/messages_runner.dart';

void main() {
  test('messages command writes assignment messages to a file', () async {
    final tempDir = await Directory.systemTemp.createTemp('jwb_messages_');
    addTearDown(() => tempDir.delete(recursive: true));
    final input = File('${tempDir.path}/workbook.yaml');
    final output = File('${tempDir.path}/messages.txt');
    await input.writeAsString(_validRegularYaml);

    final runner = CommandRunner<void>('jwb', 'desc')
      ..addCommand(MessagesCommand());
    await runner.run([
      'messages',
      input.path,
      '--period',
      '1-7 February',
      '--format',
      'text',
      '--all-assignments',
      '--output',
      output.path,
    ]);

    final content = await output.readAsString();
    expect(content, contains('Consideration'));
    expect(content, contains('Presenter'));
    expect(content, contains('1-7 February'));
  });

  test('messages command filters by exact assignee', () async {
    final tempDir = await Directory.systemTemp.createTemp('jwb_messages_');
    addTearDown(() => tempDir.delete(recursive: true));
    final input = File('${tempDir.path}/workbook.yaml');
    final output = File('${tempDir.path}/for.txt');
    await input.writeAsString(_validRegularYaml);

    final runner = CommandRunner<void>('jwb', 'desc')
      ..addCommand(MessagesCommand());
    await runner.run([
      'messages',
      input.path,
      '--for',
      'Bible Reader',
      '--format',
      'text',
      '--output',
      output.path,
    ]);

    final content = await output.readAsString();
    expect(content, contains('Bible Reader'));
    expect(content, isNot(contains('Consideration')));
  });

  test('messages command selects one assignment ID', () async {
    final tempDir = await Directory.systemTemp.createTemp('jwb_messages_');
    addTearDown(() => tempDir.delete(recursive: true));
    final input = File('${tempDir.path}/workbook.yaml');
    final output = File('${tempDir.path}/id.txt');
    await input.writeAsString(_validRegularYaml);

    final runner = CommandRunner<void>('jwb', 'desc')
      ..addCommand(MessagesCommand());
    await runner.run([
      'messages',
      input.path,
      '--assignment-id',
      'doc-1-assignment-2',
      '--all-assignments',
      '--format',
      'text',
      '--output',
      output.path,
    ]);

    final content = await output.readAsString();
    expect(content, contains('Consideration'));
    expect(content, isNot(contains('Leitura da Bíblia')));
  });

  test('messages command derives period automatically', () async {
    final tempDir = await Directory.systemTemp.createTemp('jwb_messages_');
    addTearDown(() => tempDir.delete(recursive: true));
    final input = File('${tempDir.path}/workbook.yaml');
    final output = File('${tempDir.path}/period.txt');
    await input.writeAsString(_validRegularYaml);

    final runner = CommandRunner<void>('jwb', 'desc')
      ..addCommand(MessagesCommand());
    await runner.run([
      'messages',
      input.path,
      '--format',
      'text',
      '--output',
      output.path,
    ]);

    final content = await output.readAsString();
    expect(content, contains('1-7'));
    expect(content, contains('February'));
  });

  test('messages command lists assignment IDs', () async {
    final tempDir = await Directory.systemTemp.createTemp('jwb_messages_');
    addTearDown(() => tempDir.delete(recursive: true));
    final input = File('${tempDir.path}/workbook.yaml');
    final output = File('${tempDir.path}/list.txt');
    await input.writeAsString(_validRegularYaml);

    final runner = CommandRunner<void>('jwb', 'desc')
      ..addCommand(MessagesCommand());
    await runner.run([
      'messages',
      input.path,
      '--list',
      '--all-assignments',
      '--output',
      output.path,
    ]);

    final content = await output.readAsString();
    expect(content, contains('doc-1-assignment-1'));
    expect(content, contains('doc-1-assignment-2'));
    expect(content, contains('Consideration'));
  });
}

const _validRegularYaml = '''
- meeting_type: regular
  week_of: "2027-02-01"
  bible_reading: "JEREMIAS 26-27"
  chairman: "Chairman"
  songs:
    opening: "Song 1"
    middle: "Song 2"
    closing: "Song 3"
  prayers:
    opening: "Opening Brother"
    closing: "Closing Brother"
  treasures:
    speech:
      title: "Treasures Speech"
      duration: "10:00"
      speaker: "Treasures Speaker"
    spiritual_gems:
      duration: "10:00"
      presenter: "Gems Presenter"
    bible_reading:
      duration: "4:00"
      student: "Bible Reader"
  ministry:
    - title: "Consideration"
      duration: "15:00"
      kind: what_would_you_say
      format: consideration
      assigned_to:
        presenter: "Presenter"
      instructions: "Use the workbook"
  christian_life:
    parts:
      - title: "Christian Life Part"
        duration: "15:00"
        format: talk
        presenter: "Presenter"
    congregation_bible_study:
      title: "Congregation Bible Study"
      duration: "30:00"
      conductor: "Conductor"
      reader: "Reader"
''';
