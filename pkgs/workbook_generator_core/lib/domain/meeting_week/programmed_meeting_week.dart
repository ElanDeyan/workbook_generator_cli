part of 'meeting_week.dart';

sealed class const ProgrammedMeetingWeek<C extends ChristianLife>({
  required super.weekOf,
  @override required final String bibleReading,
  required super.workbookLink,
  required final MeetingSongs songs,
  required final MeetingPrayers prayers,
  required final Name chairman,
  required final TreasuresFromGodsWord treasuresFromGodsWord,
  required final ApplyYourselfToMinistry applyYourselfToMinistry,
  required final C christianLife,
}) extends MeetingWeek {
  SinglePersonAssignment get initialComments;
  SinglePersonAssignment get finalComments;
}
