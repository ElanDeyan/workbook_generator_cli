import 'package:dey_dev_utils/result.dart';

enum MeetingKind {
  normal,
  visit,
  specialEvent;

  @override
  String toString() {
    switch (this) {
      case MeetingKind.normal:
        return 'normal';
      case MeetingKind.visit:
        return 'visit';
      case MeetingKind.specialEvent:
        return 'specialEvent';
    }
  }

  static Result<MeetingKind, FormatException> fromString(String value) {
    switch (value) {
      case 'normal':
        return const Ok<MeetingKind, FormatException>(MeetingKind.normal);
      case 'visit':
        return const Ok<MeetingKind, FormatException>(MeetingKind.visit);
      case 'specialEvent':
        return const Ok<MeetingKind, FormatException>(MeetingKind.specialEvent);
      default:
        return .err(
          FormatException(
            'Invalid meeting kind: $value. Expected "normal", "visit", or "specialEvent".',
          ),
          .current,
        );
    }
  }
}
