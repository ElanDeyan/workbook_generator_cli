import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:dey_dev_utils/result.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:workbook_generator_core/domain/meeting_week/assignments/assignment.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_week.dart';
import 'package:workbook_generator_core/domain/meeting_week/ministry.dart';
import 'package:workbook_generator_core/services/assignments_message_generator.dart';
import 'package:workbook_generator_core/services/yaml_parser_service.dart';
import 'package:workbook_generator_core/utils/rich_text_utils.dart';

enum _MessageFormat {
  whatsapp,
  md,
  text;

  static _MessageFormat fromString(String value) =>
      switch (value.toLowerCase()) {
        'md' => .md,
        'text' => .text,
        _ => .whatsapp,
      };

  RichTextKind get richTextKind => switch (this) {
    .whatsapp => .whatsApp,
    .md => .markdown,
    .text => .none,
  };
}

final class MessagesCommand() extends Command<void> {
  this {
    argParser
      ..addOption(
        'period',
        abbr: 'p',
        help: 'Override period text for assignment messages',
      )
      ..addOption(
        'format',
        abbr: 'f',
        help: 'Message format (whatsapp, md, text)',
        allowed: ['whatsapp', 'md', 'text'],
        defaultsTo: 'whatsapp',
      )
      ..addOption(
        'output',
        abbr: 'o',
        help: 'Output file path',
        valueHelp: 'path',
      )
      ..addOption('for', help: 'Generate messages for an exact assignee name')
      ..addOption(
        'assignment-id',
        help: 'Generate one exact assignment by its listed ID',
      )
      ..addFlag('list', help: 'List available assignment IDs')
      ..addFlag(
        'all-assignments',
        help: 'Include presenters and other non-student assignments',
      );
  }

  @override
  String get description =>
      'Generate assignment messages from a current-schema workbook YAML.';

  @override
  String get name => 'messages';

  @override
  bool get takesArguments => true;

  @override
  Future<void> run() async {
    final result = await generateMessages();
    if (result.isErr) {
      stderr.writeln('Error: ${result.err}');
      exit(1);
    }
  }

  Future<Result<void, Exception>> generateMessages() async {
    final inputPath = argResults?.arguments.firstOrNull?.trim();
    if (inputPath == null || inputPath.isEmpty) {
      return .err(Exception('Input file is required.'), .current);
    }
    final inputFile = File(inputPath);
    if (!inputFile.existsSync()) {
      return .err(Exception('Input file does not exist: $inputPath'), .current);
    }
    final periodOverride = argResults?.option('period')?.trim();
    final forName = argResults?.option('for')?.trim();
    final assignmentId = argResults?.option('assignment-id')?.trim();
    final listOnly = argResults?.flag('list') ?? false;
    final allAssignments = argResults?.flag('all-assignments') ?? false;
    if (forName != null &&
        forName.isNotEmpty &&
        assignmentId != null &&
        assignmentId.isNotEmpty) {
      return .err(
        Exception('--for and --assignment-id cannot be used together.'),
        .current,
      );
    }
    final format = _MessageFormat.fromString(
      argResults?.option('format') ?? 'whatsapp',
    );
    const parser = YamlParserService();
    final parsed = await parser.fromString(inputFile.readAsStringSync());
    if (parsed.isErr) {
      return .err(parsed.err!, .current);
    }
    final meetingResults = parsed.ok!.map(MeetingWeek.fromMap).toList();
    if (meetingResults.any((result) => result.isErr)) {
      return .err(
        Exception(
          meetingResults
              .where((result) => result.isErr)
              .map((result) => result.err)
              .join('\n'),
        ),
        .current,
      );
    }
    final locale =
        Platform.localeName.split('.').firstOrNull ?? Platform.localeName;
    await initializeDateFormatting(locale);
    final entries = <_AssignmentEntry>[];
    var documentIndex = 0;
    for (final meetingResult in meetingResults) {
      final week = meetingResult.ok!;
      var assignmentIndex = 0;
      for (final assignment in week.assignments) {
        assignmentIndex++;
        final id = 'doc-${documentIndex + 1}-assignment-$assignmentIndex';
        final title = switch (assignment) {
          BibleReadingAssignment(:final title) => title,
          SchemaMinistryPart(:final title) => title,
          _ => '',
        };
        final names = switch (assignment) {
          BibleReadingAssignment(:final reader) => [reader.self],
          SchemaMinistryPart(:final assignedTo) => switch (assignedTo) {
            ConsiderationMinistryParticipants(:final presenter) => [
              presenter.self,
            ],
            DiscourseMinistryParticipants(:final student) => [student.self],
            DemonstrationMinistryParticipants(:final student, :final helper) =>
              [student.self, helper.self],
          },
          _ => <String>[],
        };
        final isStudentAssignment = switch (assignment) {
          BibleReadingAssignment() => true,
          SchemaMinistryPart(:final format, :final assignedTo) =>
            (format == MinistryFormat.demonstration ||
                    format == MinistryFormat.discourse) &&
                switch (assignedTo) {
                  DiscourseMinistryParticipants() ||
                  DemonstrationMinistryParticipants() => true,
                  ConsiderationMinistryParticipants() => false,
                },
          _ => false,
        };
        if (!allAssignments && !isStudentAssignment) {
          continue;
        }
        if (forName != null && forName.isNotEmpty && !names.contains(forName)) {
          continue;
        }
        if (assignmentId != null &&
            assignmentId.isNotEmpty &&
            id != assignmentId) {
          continue;
        }
        entries.add(
          _AssignmentEntry(
            id: id,
            weekOf: week.weeksMonday,
            title: title,
            names: names,
            assignment: assignment,
            period: periodOverride?.isNotEmpty == true
                ? periodOverride!
                : _periodFor(week, locale),
          ),
        );
      }
      documentIndex++;
    }
    if (listOnly) {
      final content = entries
          .map(
            (entry) =>
                '${entry.id}\t${entry.weekOf}\t${entry.title}\t'
                '${entry.names.join(" e ")}',
          )
          .join('\n');
      final output = argResults?.option('output')?.trim();
      if (output == null || output.isEmpty) {
        stdout.writeln(content);
      } else {
        await File(output).writeAsString(content);
      }
      return const .ok(null);
    }
    final content = entries
        .map(
          (entry) => generateAssignmentsMessage(
            assignments: [entry.assignment],
            periodText: entry.period,
            richTextKind: format.richTextKind,
          ),
        )
        .where((message) => message.isNotEmpty)
        .join('\n\n');
    final output = argResults?.option('output')?.trim();
    if (output == null || output.isEmpty) {
      stdout.writeln(content);
    } else {
      await File(output).writeAsString(content);
    }

    return const .ok(null);
  }
}

final class const _AssignmentEntry({
  required final String id,
  required final String weekOf,
  required final String title,
  required final List<String> names,
  required final Object assignment,
  required final String period,
});

String _periodFor(MeetingWeek week, String locale) {
  final monday = week.weekOf;
  final sunday = monday.add(const Duration(days: 6));
  final dateFormat = DateFormat('d MMMM', locale);
  final mondayText = dateFormat.format(monday);
  final sundayText = dateFormat.format(sunday);
  if (monday.year == sunday.year && monday.month == sunday.month) {
    return '${monday.day}-${sunday.day} '
        '${DateFormat('MMMM', locale).format(sunday)}';
  }
  if (monday.year == sunday.year) {
    return '$mondayText-$sundayText';
  }
  return '$mondayText ${monday.year}-$sundayText ${sunday.year}';
}
