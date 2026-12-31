import 'dart:collection';

import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/meeting_week/assignments/assignment.dart';
import 'package:workbook_generator_core/domain/meeting_week/source_material.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';

enum MinistryAssignmentKind({
  required final String legacyJsonValue,
  required final String schemaJsonValue,
}) {
  startingAConversation(
    legacyJsonValue: 'starting_a_conversation',
    schemaJsonValue: 'starting_conversations',
  ),
  followingUp(
    legacyJsonValue: 'following_up',
    schemaJsonValue: 'cultivating_interest',
  ),
  whatWouldYouSay(
    legacyJsonValue: 'what_would_you_say',
    schemaJsonValue: 'what_would_you_say',
  ),
  makingDisciples(
    legacyJsonValue: 'making_disciples',
    schemaJsonValue: 'making_disciples',
  ),
  explainingYourBeliefs(
    legacyJsonValue: 'explaining_your_beliefs',
    schemaJsonValue: 'explaining_beliefs',
  ),
  talk(legacyJsonValue: 'talk', schemaJsonValue: 'discourse');

  static Result<MinistryAssignmentKind, FormatException> fromJsonValue(
    String jsonValue,
  ) {
    for (final kind in MinistryAssignmentKind.values) {
      if (kind.legacyJsonValue == jsonValue) {
        return .ok(kind);
      }
    }
    return .err(
      FormatException('Invalid MinistryAssignmentKind: $jsonValue'),
      .current,
    );
  }

  static Result<MinistryAssignmentKind, FormatException> fromSchemaJsonValue(
    String jsonValue,
  ) {
    for (final kind in MinistryAssignmentKind.values) {
      if (kind.schemaJsonValue == jsonValue) {
        return .ok(kind);
      }
    }
    return .err(
      FormatException('Invalid schema MinistryAssignmentKind: $jsonValue'),
      .current,
    );
  }
}

enum MinistryFormat({required final String jsonValue}) {
  demonstration(jsonValue: 'demonstration'),
  consideration(jsonValue: 'consideration'),
  discourse(jsonValue: 'discourse');

  static Result<MinistryFormat, FormatException> fromJsonValue(
    String jsonValue,
  ) {
    for (final format in MinistryFormat.values) {
      if (format.jsonValue == jsonValue) {
        return .ok(format);
      }
    }
    return .err(
      FormatException('Invalid MinistryFormat: $jsonValue'),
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
  required final UnmodifiableListView<SchemaMinistryPart> parts,
}) {
  @override
  String toString() {
    return 'ApplyYourselfToMinistry(parts: $parts)';
  }

  static Result<ApplyYourselfToMinistry, FormatException> fromMap(
    List<Map<String, Object?>> dartListOfMaps,
  ) {
    final parts = <SchemaMinistryPart>[];
    for (final item in dartListOfMaps) {
      final result = MinistryAssignment.fromMap(item);
      if (result.isErr) {
        return .err(
          FormatException('Error parsing assignment: ${result.err}'),
          .current,
        );
      }
      final part = _fromLegacyAssignment(result.ok!);
      if (part.isErr) {
        return .err(part.err!, .current);
      }
      parts.add(part.ok!);
    }

    return .ok(.new(parts: .new(parts)));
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
    return .ok(.new(parts: .new(assignments)));
  }
}

Result<SchemaMinistryPart, FormatException> _fromLegacyAssignment(
  MinistryAssignment assignment,
) {
  final format = switch (assignment.kind) {
    .startingAConversation ||
    .followingUp ||
    .makingDisciples ||
    .explainingYourBeliefs => MinistryFormat.demonstration,
    .whatWouldYouSay => MinistryFormat.consideration,
    .talk => MinistryFormat.discourse,
  };
  final assignedTo = switch (assignment.kind) {
    .whatWouldYouSay =>
      assignment.names.firstOrNull == null
          ? null
          : ConsiderationMinistryParticipants(
              presenter: assignment.names.first,
            ),
    .talk =>
      assignment.names.firstOrNull == null
          ? null
          : DiscourseMinistryParticipants(student: assignment.names.first),
    _ =>
      assignment.names.length < 2
          ? null
          : DemonstrationMinistryParticipants(
              student: assignment.names.first,
              helper: assignment.names[1],
            ),
  };
  if (assignedTo == null) {
    return .err(
      const .new('Legacy ministry assignment has invalid participants.'),
      .current,
    );
  }
  return .ok(
    .new(
      title: assignment.title,
      duration: assignment.duration,
      kind: assignment.kind,
      format: format,
      assignedTo: assignedTo,
      counselLesson: null,
      scene:
          format == .demonstration &&
              (assignment.kind == .startingAConversation ||
                  assignment.kind == .followingUp)
          ? 'door_to_door'
          : null,
      sourceMaterial: null,
      instructions: assignment.description,
      auxiliaryRoom: null,
      mentionedVideo: null,
    ),
  );
}

sealed class const SchemaMinistryAssignedTo();

final class const ConsiderationMinistryParticipants({
  required final Name presenter,
}) extends SchemaMinistryAssignedTo;

final class const DiscourseMinistryParticipants({required final Name student})
    extends SchemaMinistryAssignedTo;

final class const DemonstrationMinistryParticipants({
  required final Name student,
  required final Name helper,
}) extends SchemaMinistryAssignedTo;

final class const SchemaCounselLesson({
  required final String publicationCode,
  required final String reference,
});

final class SchemaMinistryPart {
  new({
    required this.title,
    required this.duration,
    required this.kind,
    required this.format,
    required this.assignedTo,
    required this.counselLesson,
    required this.scene,
    required this.sourceMaterial,
    required this.instructions,
    required this.auxiliaryRoom,
    required this.mentionedVideo,
  }) {
    _validate();
  }

  final String title;
  final Duration duration;
  final MinistryAssignmentKind kind;
  final MinistryFormat format;
  final SchemaMinistryAssignedTo assignedTo;
  final SchemaCounselLesson? counselLesson;
  final String? scene;
  final SourceMaterial? sourceMaterial;
  final String? instructions;
  final String? auxiliaryRoom;
  final VideoReference? mentionedVideo;

  void _validate() {
    switch (format) {
      case .demonstration:
        if (kind != .startingAConversation &&
            kind != .followingUp &&
            kind != .makingDisciples &&
            kind != .explainingYourBeliefs) {
          throw ArgumentError.value(
            kind,
            'kind',
            'Invalid demonstration kind.',
          );
        }
        if (assignedTo is! DemonstrationMinistryParticipants) {
          throw ArgumentError.value(
            assignedTo,
            'assignedTo',
            'Demonstration requires student and helper.',
          );
        }
        if ((kind == .startingAConversation || kind == .followingUp) &&
            scene == null) {
          throw ArgumentError.value(
            scene,
            'scene',
            'Scene is required for this demonstration kind.',
          );
        }
        if (scene != null &&
            scene != 'door_to_door' &&
            scene != 'informal_witnessing' &&
            scene != 'public_witnessing') {
          throw ArgumentError.value(scene, 'scene', 'Invalid scene.');
        }
      case .consideration:
        if (kind != .whatWouldYouSay) {
          throw ArgumentError.value(
            kind,
            'kind',
            'Invalid consideration kind.',
          );
        }
        if (assignedTo is! ConsiderationMinistryParticipants) {
          throw ArgumentError.value(
            assignedTo,
            'assignedTo',
            'Consideration requires a presenter.',
          );
        }
        if (counselLesson != null ||
            scene != null ||
            sourceMaterial != null ||
            auxiliaryRoom != null ||
            mentionedVideo != null) {
          throw ArgumentError(
            'Consideration contains unsupported ministry fields.',
          );
        }
      case .discourse:
        if (kind != .talk && kind != .explainingYourBeliefs) {
          throw ArgumentError.value(kind, 'kind', 'Invalid discourse kind.');
        }
        if (assignedTo is! DiscourseMinistryParticipants) {
          throw ArgumentError.value(
            assignedTo,
            'assignedTo',
            'Discourse requires a student.',
          );
        }
        if (scene != null) {
          throw ArgumentError.value(scene, 'scene', 'Discourse has no scene.');
        }
    }
  }

  static Result<SchemaMinistryPart, FormatException> fromMap(
    Map<String, Object?> dartMap, {
    bool allowAuxiliaryRoom = true,
  }) {
    final formatValue = dartMap['format'];
    final kindValue = dartMap['kind'];
    final title = dartMap['title'];
    final durationString = dartMap['duration'];
    final assignedToMap = dartMap['assigned_to'];
    if (title is! String ||
        title.trim().isEmpty ||
        durationString is! String ||
        kindValue is! String ||
        formatValue is! String ||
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
    final kindResult = MinistryAssignmentKind.fromSchemaJsonValue(kindValue);
    if (kindResult.isErr) {
      return .err(kindResult.err!, .current);
    }
    final formatResult = MinistryFormat.fromJsonValue(formatValue);
    if (formatResult.isErr) {
      return .err(formatResult.err!, .current);
    }
    final kind = kindResult.ok!;
    final format = formatResult.ok!;

    final assignedTo = _parseAssignedTo(format, assignedToMap);
    if (assignedTo.isErr) {
      return .err(assignedTo.err!, .current);
    }

    final allowedKeys = switch (format) {
      MinistryFormat.demonstration => {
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
      MinistryFormat.consideration => {
        'title',
        'duration',
        'kind',
        'format',
        'assigned_to',
        'instructions',
      },
      MinistryFormat.discourse => {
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
    };
    if (allowedKeys.isEmpty ||
        dartMap.keys.any((key) => !allowedKeys.contains(key))) {
      return .err(
        const .new('Invalid or unsupported schema ministry format.'),
        .current,
      );
    }
    if (format == .demonstration &&
        (kind != .startingAConversation &&
            kind != .followingUp &&
            kind != .makingDisciples &&
            kind != .explainingYourBeliefs)) {
      return .err(const .new('Invalid demonstration kind.'), .current);
    }
    if (format == .demonstration &&
        (kind == .startingAConversation || kind == .followingUp) &&
        dartMap['scene'] is! String) {
      return .err(
        const .new('Scene is required for this demonstration kind.'),
        .current,
      );
    }
    if (format == .consideration && kind != .whatWouldYouSay) {
      return .err(const .new('Invalid consideration kind.'), .current);
    }
    if (format == .discourse &&
        kind != .talk &&
        kind != .explainingYourBeliefs) {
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
    if ((format == .demonstration || format == .discourse) &&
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
  MinistryFormat format,
  Map<String, Object?> dartMap,
) {
  final presenter = dartMap['presenter'];
  final student = dartMap['student'];
  final helper = dartMap['helper'];
  if (format == .consideration) {
    if (presenter is! String ||
        presenter.trim().isEmpty ||
        dartMap.keys.any((key) => key != 'presenter')) {
      return .err(const .new('Invalid consideration assigned_to.'), .current);
    }
    return .ok(ConsiderationMinistryParticipants(presenter: Name(presenter)));
  }
  if (format == .discourse) {
    if (student is! String ||
        student.trim().isEmpty ||
        dartMap.keys.any((key) => key != 'student')) {
      return .err(const .new('Invalid discourse assigned_to.'), .current);
    }
    return .ok(DiscourseMinistryParticipants(student: Name(student)));
  }
  if (format == .demonstration) {
    if (student is! String ||
        student.trim().isEmpty ||
        helper is! String ||
        helper.trim().isEmpty ||
        dartMap.keys.any((key) => key != 'student' && key != 'helper')) {
      return .err(const .new('Invalid demonstration assigned_to.'), .current);
    }
    return .ok(
      DemonstrationMinistryParticipants(
        student: Name(student),
        helper: Name(helper),
      ),
    );
  }
  return .err(const .new('Invalid ministry format.'), .current);
}
