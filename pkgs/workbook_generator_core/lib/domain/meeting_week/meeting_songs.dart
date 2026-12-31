import 'package:dey_dev_utils/result.dart';

final class const MeetingSongs({
  required final String opening,
  required final String middle,
  required final String closing,
}) {
  String get first => opening;
  String get last => closing;
  String operator [](int index) => switch (index) {
    0 => opening,
    1 => middle,
    2 => closing,
    _ => throw RangeError.index(index, this, 'index', null, 3),
  };

  static Result<MeetingSongs, FormatException> tryParse(
    Map<String, dynamic> dartMap,
  ) {
    if (dartMap.keys.any(
      (key) => key != 'opening' && key != 'middle' && key != 'closing',
    )) {
      return .err(
        const .new('MeetingSongs contains unsupported keys.'),
        .current,
      );
    }
    final opening = dartMap['opening'];
    if (opening is! String || opening.trim().isEmpty) {
      return .err(
        const .new('MeetingSongs contains invalid opening value.'),
        .current,
      );
    }

    final middle = dartMap['middle'];
    if (middle is! String || middle.trim().isEmpty) {
      return .err(
        const .new('MeetingSongs contains invalid middle value.'),
        .current,
      );
    }

    final closing = dartMap['closing'];
    if (closing is! String || closing.trim().isEmpty) {
      return .err(
        const .new('MeetingSongs contains invalid closing value.'),
        .current,
      );
    }

    return .ok(.new(opening: opening, middle: middle, closing: closing));
  }
}
