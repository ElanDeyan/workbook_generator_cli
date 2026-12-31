import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';

final class const MeetingPrayers({
  required final Name opening,
  required final Name closing,
}) {
  static Result<MeetingPrayers, FormatException> tryParse(
    Map<String, dynamic> dartMap,
  ) {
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
}
