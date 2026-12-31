import 'package:test/test.dart';
import 'package:workbook_generator_core/domain/meeting_week/ministry.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';
import 'package:workbook_generator_core/services/assignments_message_generator.dart';

void main() {
  test('generates a message for a schema ministry consideration', () {
    const assignment = SchemaMinistryPart(
      title: 'Consideration',
      duration: Duration(minutes: 15),
      kind: 'what_would_you_say',
      format: 'consideration',
      assignedTo: SchemaMinistryAssignedTo(
        presenter: Name('Presenter'),
        student: null,
        helper: null,
      ),
      counselLesson: null,
      hasCounselLesson: false,
      scene: null,
      sourceMaterial: null,
      instructions: 'Use the workbook',
      auxiliaryRoom: null,
      mentionedVideo: null,
    );

    final message = generateAssignmentsMessage(
      assignments: [assignment],
      periodText: '1-7 February',
    );

    expect(message, contains('Consideration'));
    expect(message, contains('Presenter'));
    expect(message, contains('Use the workbook'));
    expect(message, contains('1-7 February'));
  });
}
