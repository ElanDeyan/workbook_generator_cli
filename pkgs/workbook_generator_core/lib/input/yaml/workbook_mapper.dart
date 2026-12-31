import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_week.dart';
import 'package:workbook_generator_core/domain/meeting_week/workbook.dart';
import 'package:workbook_generator_core/input/yaml/workbook_parser.dart';

final class const WorkbookMapper() {
  Result<Workbook, WorkbookParseException> map(List<Object?> documents) {
    final weeks = <MeetingWeek>[];
    var weekIndex = 0;
    for (final document in documents) {
      if (document is! Iterable<Object?>) {
        return .err(
          const WorkbookParseException(
            path: 'weeks',
            message: 'Expected a list of meeting weeks.',
          ),
          .current,
        );
      }
      for (final item in document) {
        if (item is! Map<String, Object?>) {
          return .err(
            WorkbookParseException(
              path: 'weeks[$weekIndex]',
              message: 'Expected a meeting week object.',
            ),
            .current,
          );
        }
        final result = MeetingWeek.fromMap(item);
        if (result.isErr) {
          return .err(
            WorkbookParseException(
              path: 'weeks[$weekIndex]',
              message: result.err!.message,
            ),
            .current,
          );
        }
        weeks.add(result.ok!);
        weekIndex++;
      }
    }
    if (weeks.isEmpty) {
      return .err(
        const WorkbookParseException(
          path: 'weeks',
          message: 'Must contain at least one meeting week.',
        ),
        .current,
      );
    }
    final seenWeeks = <String>{};
    for (final week in weeks) {
      if (!seenWeeks.add(week.weeksMonday)) {
        return .err(
          WorkbookParseException(
            path: 'weeks',
            message: 'Duplicate meeting week: ${week.weeksMonday}.',
          ),
          .current,
        );
      }
    }
    return .ok(Workbook(meetingWeeks: weeks));
  }
}
