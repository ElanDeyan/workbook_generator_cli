import 'dart:collection';

import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/meeting_week/assignments/assignment.dart';
import 'package:workbook_generator_core/domain/meeting_week/source_material.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';

enum MinistryAssignmentKind({required final String jsonValue}) {
  startingAConversation(jsonValue: 'starting_a_conversation'),
  followingUp(jsonValue: 'following_up'),
  whatWouldYouSay(jsonValue: 'what_would_you_say'),
  makingDisciples(jsonValue: 'making_disciples'),
  explainingYourBeliefs(jsonValue: 'explaining_your_beliefs'),
  talk(jsonValue: 'talk');

  static Result<MinistryAssignmentKind, FormatException> fromJsonValue(
    String jsonValue,
  ) {
    for (final kind in MinistryAssignmentKind.values) {
      if (kind.jsonValue == jsonValue) {
        return .ok(kind);
      }
    }
    return .err(
      FormatException('Invalid MinistryAssignmentKind: $jsonValue'),
      .current,
    );
  }
}

enum SchoolPublicationReference({required final String publicationCode}) {
  teaching(publicationCode: 'th'),
  lovePeople(publicationCode: 'lmd');

  static Result<SchoolPublicationReference, FormatException>
  fromPublicationCode(String publicationCode) {
    for (final reference in SchoolPublicationReference.values) {
      if (reference.publicationCode == publicationCode) {
        return .ok(reference);
      }
    }
    return .err(
      FormatException('Invalid SchoolPublicationReference: $publicationCode'),
      .current,
    );
  }
}

final class const ApplyYourselfToMinistry({
  required final UnmodifiableListView<MinistryAssignment> assignments,
  final UnmodifiableListView<SchemaMinistryPart>? schemaAssignments,
}) {
  @override
  String toString() {
    return 'ApplyYourselfToMinistry(assignments: $assignments)';
  }

  static Result<ApplyYourselfToMinistry, FormatException> fromMap(
    List<Map<String, Object?>> dartListOfMaps,
  ) {
    final assignments = <MinistryAssignment>[];
    for (final item in dartListOfMaps) {
      final result = MinistryAssignment.fromMap(item);
      if (result.isErr) {
        return .err(
          FormatException('Error parsing assignment: ${result.err}'),
          .current,
        );
      }
      assignments.add(result.ok!);
    }

    return .ok(.new(assignments: .new(assignments)));
  }

  static Result<ApplyYourselfToMinistry, FormatException> fromSchemaMap(
    List<Object?> dartList, {
    bool allowAuxiliaryRoom = true,
  }) {
    if (dartList.isEmpty) {
      return .err(
        const .new('Ministry must contain at least one part.'),
        .current,
      );
    }
    final assignments = <SchemaMinistryPart>[];
    for (final item in dartList) {
      if (item is! Map<String, Object?>) {
        return .err(const .new('Ministry entries must be objects.'), .current);
      }
      final result = SchemaMinistryPart.fromMap(
        item,
        allowAuxiliaryRoom: allowAuxiliaryRoom,
      );
      if (result.isErr) {
        return .err(result.err!, .current);
      }
      assignments.add(result.ok!);
    }
    return .ok(
      .new(assignments: .new([]), schemaAssignments: .new(assignments)),
    );
  }
}

final class const SchemaMinistryAssignedTo({
  required final Name? presenter,
  required final Name? student,
  required final Name? helper,
});

final class const SchemaCounselLesson({
  required final String publicationCode,
  required final String reference,
});

final class const SchemaMinistryPart({
  required final String title,
  required final Duration duration,
  required final String kind,
  required final String format,
  required final SchemaMinistryAssignedTo assignedTo,
  required final SchemaCounselLesson? counselLesson,
  required final bool hasCounselLesson,
  required final String? scene,
  required final SourceMaterial? sourceMaterial,
  required final String? instructions,
  required final String? auxiliaryRoom,
  required final VideoReference? mentionedVideo,
}) {
  static Result<SchemaMinistryPart, FormatException> fromMap(
    Map<String, Object?> dartMap, {
    bool allowAuxiliaryRoom = true,
  }) {
    final format = dartMap['format'];
    final kind = dartMap['kind'];
    final title = dartMap['title'];
    final durationString = dartMap['duration'];
    final assignedToMap = dartMap['assigned_to'];
    if (title is! String ||
        title.trim().isEmpty ||
        durationString is! String ||
        kind is! String ||
        format is! String ||
        assignedToMap is! Map<String, Object?>) {
      return .err(const .new('Invalid schema ministry part.'), .current);
    }
    final durationParts = durationString.split(':');
    if (!RegExp(r'^[0-9]+:[0-5][0-9]$').hasMatch(durationString)) {
      return .err(
        const .new('Duration must be in the format "mm:ss".'),
        .current,
      );
    }
    final minutes = int.tryParse(durationParts[0]);
    final seconds = int.tryParse(durationParts[1]);
    if (minutes == null || seconds == null || seconds > 59) {
      return .err(
        const .new('Duration must contain valid integers.'),
        .current,
      );
    }
    final duration = Duration(minutes: minutes, seconds: seconds);

    final assignedTo = _parseAssignedTo(format, assignedToMap);
    if (assignedTo.isErr) {
      return .err(assignedTo.err!, .current);
    }

    final allowedKeys = switch (format) {
      'demonstration' => {
        'title',
        'duration',
        'kind',
        'format',
        'assigned_to',
        'scene',
        'source_material',
        'instructions',
        'auxiliary_room',
        'mentioned_video',
        'counsel_lesson',
      },
      'consideration' => {
        'title',
        'duration',
        'kind',
        'format',
        'assigned_to',
        'instructions',
      },
      'discourse' => {
        'title',
        'duration',
        'kind',
        'format',
        'assigned_to',
        'source_material',
        'instructions',
        'mentioned_video',
        'auxiliary_room',
        'counsel_lesson',
      },
      _ => <String>{},
    };
    if (allowedKeys.isEmpty ||
        dartMap.keys.any((key) => !allowedKeys.contains(key))) {
      return .err(
        const .new('Invalid or unsupported schema ministry format.'),
        .current,
      );
    }
    if (format == 'demonstration' &&
        (kind != 'starting_conversations' &&
            kind != 'cultivating_interest' &&
            kind != 'making_disciples' &&
            kind != 'explaining_beliefs')) {
      return .err(const .new('Invalid demonstration kind.'), .current);
    }
    if (format == 'demonstration' &&
        (kind == 'starting_conversations' || kind == 'cultivating_interest') &&
        dartMap['scene'] is! String) {
      return .err(
        const .new('Scene is required for this demonstration kind.'),
        .current,
      );
    }
    if (format == 'consideration' && (kind != 'what_would_you_say')) {
      return .err(const .new('Invalid consideration kind.'), .current);
    }
    if (format == 'discourse' &&
        kind != 'discourse' &&
        kind != 'explaining_beliefs') {
      return .err(const .new('Invalid discourse kind.'), .current);
    }

    final auxiliaryRoom = dartMap['auxiliary_room'];
    if (!allowAuxiliaryRoom && dartMap.containsKey('auxiliary_room')) {
      return .err(
        const .new('Auxiliary room is not allowed during a visit.'),
        .current,
      );
    }
    if (dartMap.containsKey('auxiliary_room') &&
        (auxiliaryRoom is! String || auxiliaryRoom.trim().isEmpty)) {
      return .err(
        const .new('Auxiliary room must be a non-empty string.'),
        .current,
      );
    }

    final counselLessonValue = dartMap['counsel_lesson'];
    final hasCounselLesson = dartMap.containsKey('counsel_lesson');
    if ((format == 'demonstration' || format == 'discourse') &&
        !hasCounselLesson) {
      return .err(
        const .new('Counsel lesson is required for this ministry part.'),
        .current,
      );
    }
    SchemaCounselLesson? counselLesson;
    if (counselLessonValue is Map<String, Object?>) {
      if (counselLessonValue.keys.any(
        (key) => key != 'publication_code' && key != 'reference',
      )) {
        return .err(
          const .new('Counsel lesson contains unsupported keys.'),
          .current,
        );
      }
      final code = counselLessonValue['publication_code'];
      final reference = counselLessonValue['reference'];
      if (code is! String ||
          (code != 'th' && code != 'lmd') ||
          reference is! String ||
          reference.trim().isEmpty) {
        return .err(const .new('Invalid counsel lesson.'), .current);
      }
      counselLesson = .new(publicationCode: code, reference: reference);
    } else if (counselLessonValue != null) {
      return .err(
        const .new('Counsel lesson must be an object or null.'),
        .current,
      );
    }

    final sourceMaterialValue = dartMap['source_material'];
    SourceMaterial? sourceMaterial;
    if (sourceMaterialValue is Map<String, Object?>) {
      final result = SourceMaterial.tryParse(sourceMaterialValue);
      if (result.isErr) {
        return .err(result.err!, .current);
      }
      sourceMaterial = result.ok;
    } else if (dartMap.containsKey('source_material')) {
      return .err(const .new('Source material must be an object.'), .current);
    }
    final mentionedVideoValue = dartMap['mentioned_video'];
    VideoReference? mentionedVideo;
    if (mentionedVideoValue is Map<String, Object?>) {
      final result = VideoReference.tryParse(mentionedVideoValue);
      if (result.isErr) {
        return .err(result.err!, .current);
      }
      mentionedVideo = result.ok;
    } else if (dartMap.containsKey('mentioned_video')) {
      return .err(const .new('Mentioned video must be an object.'), .current);
    }

    final scene = dartMap['scene'];
    if (dartMap.containsKey('scene') &&
        (scene is! String ||
            (scene != 'door_to_door' &&
                scene != 'informal_witnessing' &&
                scene != 'public_witnessing'))) {
      return .err(const .new('Invalid scene.'), .current);
    }
    final instructions = dartMap['instructions'];
    if (dartMap.containsKey('instructions') &&
        (instructions is! String || instructions.trim().isEmpty)) {
      return .err(
        const .new('Instructions must be a non-empty string.'),
        .current,
      );
    }

    return .ok(
      .new(
        title: title,
        duration: duration,
        kind: kind,
        format: format,
        assignedTo: assignedTo.ok!,
        counselLesson: counselLesson,
        hasCounselLesson: hasCounselLesson,
        scene: scene is String ? scene : null,
        sourceMaterial: sourceMaterial,
        instructions: instructions is String ? instructions : null,
        auxiliaryRoom: auxiliaryRoom is String ? auxiliaryRoom : null,
        mentionedVideo: mentionedVideo,
      ),
    );
  }
}

Result<SchemaMinistryAssignedTo, FormatException> _parseAssignedTo(
  String format,
  Map<String, Object?> dartMap,
) {
  final presenter = dartMap['presenter'];
  final student = dartMap['student'];
  final helper = dartMap['helper'];
  if (format == 'consideration') {
    if (presenter is! String ||
        presenter.trim().isEmpty ||
        dartMap.keys.any((key) => key != 'presenter')) {
      return .err(const .new('Invalid consideration assigned_to.'), .current);
    }
    return .ok(.new(presenter: Name(presenter), student: null, helper: null));
  }
  if (format == 'discourse') {
    if (student is! String ||
        student.trim().isEmpty ||
        dartMap.keys.any((key) => key != 'student')) {
      return .err(const .new('Invalid discourse assigned_to.'), .current);
    }
    return .ok(.new(presenter: null, student: Name(student), helper: null));
  }
  if (format == 'demonstration') {
    if (student is! String ||
        student.trim().isEmpty ||
        helper is! String ||
        helper.trim().isEmpty ||
        dartMap.keys.any((key) => key != 'student' && key != 'helper')) {
      return .err(const .new('Invalid demonstration assigned_to.'), .current);
    }
    return .ok(
      .new(presenter: null, student: Name(student), helper: Name(helper)),
    );
  }
  return .err(const .new('Invalid ministry format.'), .current);
}
