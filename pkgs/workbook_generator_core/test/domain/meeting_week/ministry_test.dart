import 'package:test/test.dart';
import 'package:workbook_generator_core/domain/meeting_week/ministry.dart';
import 'package:workbook_generator_core/domain/meeting_week/source_material.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';

void main() {
  test(
    'keeps source material separate from an explicit null counsel lesson',
    () {
      final part = SchemaMinistryPart(
        title: 'Student assignment',
        duration: const Duration(minutes: 5),
        kind: MinistryAssignmentKind.makingDisciples,
        format: MinistryFormat.demonstration,
        assignedTo: const DemonstrationMinistryParticipants(
          student: Name('Alex'),
          helper: Name('Sam'),
        ),
        counselLesson: null,
        scene: null,
        sourceMaterial: const SourceMaterial(
          publicationCode: 'lmd',
          reference: 'lesson 11 point 3',
        ),
        instructions: 'Apply the material.',
        auxiliaryRoom: null,
        mentionedVideo: null,
      );

      expect(part.sourceMaterial?.reference, 'lesson 11 point 3');
      expect(part.counselLesson, isNull);
    },
  );

  test('rejects a kind that does not match the format', () {
    expect(
      () => SchemaMinistryPart(
        title: 'Invalid',
        duration: const Duration(minutes: 5),
        kind: MinistryAssignmentKind.talk,
        format: MinistryFormat.consideration,
        assignedTo: const ConsiderationMinistryParticipants(
          presenter: Name('Alex'),
        ),
        counselLesson: null,
        scene: null,
        sourceMaterial: null,
        instructions: null,
        auxiliaryRoom: null,
        mentionedVideo: null,
      ),
      throwsArgumentError,
    );
  });

  test('rejects participants that do not match the format', () {
    expect(
      () => SchemaMinistryPart(
        title: 'Invalid',
        duration: const Duration(minutes: 5),
        kind: MinistryAssignmentKind.talk,
        format: MinistryFormat.discourse,
        assignedTo: const ConsiderationMinistryParticipants(
          presenter: Name('Alex'),
        ),
        counselLesson: null,
        scene: null,
        sourceMaterial: null,
        instructions: null,
        auxiliaryRoom: null,
        mentionedVideo: null,
      ),
      throwsArgumentError,
    );
  });

  test('requires a scene for starting conversations', () {
    expect(
      () => SchemaMinistryPart(
        title: 'Starting conversation',
        duration: const Duration(minutes: 3),
        kind: MinistryAssignmentKind.startingAConversation,
        format: MinistryFormat.demonstration,
        assignedTo: const DemonstrationMinistryParticipants(
          student: Name('Alex'),
          helper: Name('Sam'),
        ),
        counselLesson: null,
        scene: null,
        sourceMaterial: null,
        instructions: null,
        auxiliaryRoom: null,
        mentionedVideo: null,
      ),
      throwsArgumentError,
    );
  });

  test('rejects consideration fields that belong to student assignments', () {
    expect(
      () => SchemaMinistryPart(
        title: 'Consideration',
        duration: const Duration(minutes: 5),
        kind: MinistryAssignmentKind.whatWouldYouSay,
        format: MinistryFormat.consideration,
        assignedTo: const ConsiderationMinistryParticipants(
          presenter: Name('Alex'),
        ),
        counselLesson: null,
        scene: null,
        sourceMaterial: const SourceMaterial(
          publicationCode: 'lmd',
          reference: 'lesson 11 point 3',
        ),
        instructions: null,
        auxiliaryRoom: null,
        mentionedVideo: null,
      ),
      throwsArgumentError,
    );
  });
}
