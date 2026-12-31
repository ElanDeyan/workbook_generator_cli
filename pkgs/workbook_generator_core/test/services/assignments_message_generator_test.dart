import 'package:test/test.dart';
import 'package:workbook_generator_core/domain/meeting_week/ministry.dart';
import 'package:workbook_generator_core/domain/meeting_week/source_material.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';
import 'package:workbook_generator_core/services/assignments_message_generator.dart';

void main() {
  test('generates a message for a schema ministry consideration', () {
    final assignment = SchemaMinistryPart(
      title: 'Consideration',
      duration: const Duration(minutes: 15),
      kind: MinistryAssignmentKind.whatWouldYouSay,
      format: MinistryFormat.consideration,
      assignedTo: const ConsiderationMinistryParticipants(
        presenter: Name('Presenter'),
      ),
      counselLesson: null,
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
    expect(message, contains('Olá, querido irmão'));
    expect(message, contains('Você tem'));
    expect(message, contains('Designado'));
    expect(message, isNot(contains('Vocês têm')));
    expect(message, isNot(contains('Designados')));
  });

  test('uses plural wording for a two-person demonstration', () {
    final assignment = SchemaMinistryPart(
      title: 'Demonstration',
      duration: const Duration(minutes: 3),
      kind: MinistryAssignmentKind.startingAConversation,
      format: MinistryFormat.demonstration,
      assignedTo: const DemonstrationMinistryParticipants(
        student: Name('Student'),
        helper: Name('Helper'),
      ),
      counselLesson: null,
      scene: 'door_to_door',
      sourceMaterial: null,
      instructions: null,
      auxiliaryRoom: null,
      mentionedVideo: null,
    );

    final message = generateAssignmentsMessage(
      assignments: [assignment],
      periodText: '1-7 February',
    );

    expect(message, contains('Olá, queridos(as)'));
    expect(message, contains('Vocês têm'));
    expect(message, contains('Designados'));
  });

  test(
    'shows source material separately from an explicit null counsel lesson',
    () {
      final assignment = SchemaMinistryPart(
        title: 'Student discourse',
        duration: const Duration(minutes: 5),
        kind: MinistryAssignmentKind.talk,
        format: MinistryFormat.discourse,
        assignedTo: const DiscourseMinistryParticipants(
          student: Name('Student'),
        ),
        counselLesson: null,
        scene: null,
        sourceMaterial: const SourceMaterial(
          publicationCode: 'enjoy_life_forever',
          reference: 'lesson 20 introduction and point 1',
        ),
        instructions:
            'Apply material from Love People—Make Disciples lesson 11 point 3.',
        auxiliaryRoom: null,
        mentionedVideo: null,
      );

      final message = generateAssignmentsMessage(
        assignments: [assignment],
        periodText: '25-31 January',
      );

      expect(message, contains('Material'));
      expect(message, contains('enjoy_life_forever lesson 20'));
      expect(message, contains('Apply material'));
      expect(message, isNot(contains('Lição')));
      expect(message, contains('Olá, querido irmão'));
      expect(message, contains('Você tem'));
    },
  );
}
