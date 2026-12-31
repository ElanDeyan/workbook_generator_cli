import 'dart:collection';
import 'dart:io';

import 'package:dey_dev_utils/result.dart';
import 'package:dey_dev_utils/scope.dart';
import 'package:shared_assets/shared_assets.dart';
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
import 'package:workbook_generator_core/services/pdf_generator.dart';
import 'package:workbook_generator_core/services/yaml_parser_service.dart';
import 'package:workbook_generator_core/utils/rich_text_utils.dart';

part 'no_meeting_week.dart';
part 'overseer_visit_meeting_week.dart';
part 'programmed_meeting_week.dart';
part 'regular_meeting_week.dart';

void main(List<String> args) async {
  const yamlParser = YamlParserService();

  final result = await yamlParser.fromString(
    File('../workbook_generator_cli/sample/november_2026_imbui.yaml')
        .readAsStringSync(),
  );
  if (result.isErr) {
    print('Error parsing YAML: ${result.err}');
  } else {
    final meetingWeek = result.ok!;

    final parseResult = [
      for (final map in meetingWeek) MeetingWeek.fromMap(map),
    ];

    final txtFile = File('output.txt')..createSync();
    final pdfFile = File('output.pdf')..createSync();
    final resultBuffer = StringBuffer();

    for (final meetingWeekResult in parseResult) {
      if (meetingWeekResult.isErr) {
        print('Error parsing meeting week from map: ${meetingWeekResult.err}');
      } else {
        resultBuffer.write(
          '-----\n${meetingWeekResult.unwrap().toShareableText(richTextKind: .whatsApp)}',
        );
      }
    }

    txtFile.writeAsStringSync(resultBuffer.toString());

    final assets = await SharedAssets.load();

    final pdf = await generatePdf(
      meetingWeeks: parseResult.map((e) => e.ok).nonNulls.toSet(),
      iconProvider: assets,
    );
    pdfFile.writeAsBytesSync(pdf);
  }
}

final weekOfPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

sealed class const MeetingWeek({
  required final Uri? workbookLink,
  required final tz.TZDateTime weekOf,
}) implements ShareableText, Assigns {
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
}
