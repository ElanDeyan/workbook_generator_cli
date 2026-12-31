import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';

final class const MeetingPrayers({
  required final Name opening,
  required final Name? closing,
}) {
  Name get first => opening;
  Name get last => closing ?? opening;
  static Result<MeetingPrayers, FormatException> tryParse(
    Map<String, dynamic> dartMap,
  ) {
    if (dartMap.keys.any((key) => key != 'opening' && key != 'closing')) {
      return .err(
        const .new('MeetingPrayers contains unsupported keys.'),
        .current,
      );
    }
    final opening = dartMap['opening'];
    if (opening is! String || opening.trim().isEmpty) {
      return .err(
        const .new('MeetingPrayers contains invalid opening value.'),
        .current,
      );
    }

    final closing = dartMap['closing'];
    if (closing is! String || closing.trim().isEmpty) {
      return .err(
        const .new('MeetingPrayers contains invalid closing value.'),
        .current,
      );
    }

    return .ok(.new(opening: .new(opening), closing: .new(closing)));
  }

  static Result<MeetingPrayers, FormatException> tryParseVisit(
    Map<String, dynamic> dartMap,
  ) {
    final opening = dartMap['opening'];
    if (opening is! String || opening.trim().isEmpty) {
      return .err(
        const .new('MeetingPrayers contains invalid opening value.'),
        .current,
      );
    }
    if (dartMap.keys.any((key) => key != 'opening' && key != 'closing')) {
      return .err(
        const .new('MeetingPrayers contains unsupported keys.'),
        .current,
      );
    }

    final closing = dartMap['closing'];
    if (closing != null && (closing is! String || closing.trim().isEmpty)) {
      return .err(
        const .new('MeetingPrayers contains invalid closing value.'),
        .current,
      );
    }
    return .ok(
      .new(
        opening: .new(opening),
        closing: closing is String ? .new(closing) : null,
      ),
    );
  }
}
