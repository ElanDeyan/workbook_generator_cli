import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/meeting_week/assignments/assignment.dart';
import 'package:workbook_generator_core/domain/meeting_week/source_material.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';

final class const TreasuresFromGodsWord({
  required final SinglePersonAssignment speech,
  required final SinglePersonAssignment spiritualGems,
  required final BibleReadingAssignment bibleReading,
  final TreasuresSpeech? schemaSpeech,
  final TreasuresSpiritualGems? schemaSpiritualGems,
  final TreasuresBibleReading? schemaBibleReading,
}) {
  @override
  String toString() {
    return 'TreasuresFromGodsWord(speech: $speech, spiritualGems: '
        '$spiritualGems, bibleReading: $bibleReading)';
  }

  static Result<TreasuresFromGodsWord, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap case {
      'speech': final Map<String, Object?> speechMap,
      'spiritual_gems': final Map<String, Object?> gemsMap,
      'bible_reading': final Map<String, Object?> readingMap,
    }) {
      final speechResult = SinglePersonAssignment.fromMap(speechMap);
      final gemsResult = SinglePersonAssignment.fromMap(gemsMap);
      final readingResult = BibleReadingAssignment.fromMap(readingMap);
      if (speechResult.isErr) {
        return .err(
          .new('Error parsing speech assignment: ${speechResult.err}'),
          .current,
        );
      }
      if (gemsResult.isErr) {
        return .err(
          .new('Error parsing spiritual gems assignment: ${gemsResult.err}'),
          .current,
        );
      }
      if (readingResult.isErr) {
        return .err(
          .new('Error parsing Bible reading assignment: ${readingResult.err}'),
          .current,
        );
      }
      return .ok(
        .new(
          speech: speechResult.ok!,
          spiritualGems: gemsResult.ok!,
          bibleReading: readingResult.ok!,
        ),
      );
    }
    return .err(
      const .new(
        'Map does not contain required keys for TreasuresFromGodsWord.',
      ),
      .current,
    );
  }

  static Result<TreasuresFromGodsWord, FormatException> fromSchemaMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap.keys.any(
      (key) =>
          key != 'speech' && key != 'spiritual_gems' && key != 'bible_reading',
    )) {
      return .err(const .new('Treasures contains unsupported keys.'), .current);
    }
    if (dartMap case {
      'speech': final Map<String, Object?> speechMap,
      'spiritual_gems': final Map<String, Object?> gemsMap,
      'bible_reading': final Map<String, Object?> readingMap,
    }) {
      final speechResult = TreasuresSpeech.fromMap(speechMap);
      final gemsResult = TreasuresSpiritualGems.fromMap(gemsMap);
      final readingResult = TreasuresBibleReading.fromMap(readingMap);
      if (speechResult.isErr) {
        return .err(speechResult.err!, .current);
      }
      if (gemsResult.isErr) {
        return .err(gemsResult.err!, .current);
      }
      if (readingResult.isErr) {
        return .err(readingResult.err!, .current);
      }
      final speech = speechResult.ok!;
      final gems = gemsResult.ok!;
      final reading = readingResult.ok!;
      if (speech.duration != const Duration(minutes: 10)) {
        return .err(
          const .new('Treasures speech duration must be 10:00.'),
          .current,
        );
      }
      if (gems.duration != const Duration(minutes: 10)) {
        return .err(
          const .new('Spiritual gems duration must be 10:00.'),
          .current,
        );
      }
      if (reading.duration != const Duration(minutes: 4)) {
        return .err(
          const .new('Treasures Bible reading duration must be 4:00.'),
          .current,
        );
      }
      return .ok(
        .new(
          speech: .new(
            title: speech.title,
            duration: speech.duration,
            name: speech.speaker,
          ),
          spiritualGems: .new(
            title: 'Joias espirituais',
            duration: gems.duration,
            name: gems.presenter,
          ),
          bibleReading: .new(
            title: 'Leitura da Bíblia',
            duration: reading.duration,
            reader: reading.student,
            schoolPublicationReference: null,
          ),
          schemaSpeech: speech,
          schemaSpiritualGems: gems,
          schemaBibleReading: reading,
        ),
      );
    }
    return .err(
      const .new('Treasures does not contain required schema keys.'),
      .current,
    );
  }
}

final class const TreasuresSpeech({
  required final String title,
  required final Duration duration,
  required final Name speaker,
  final SourceMaterial? sourceMaterial,
  final VideoReference? bookIntroductionVideo,
}) {
  static Duration _parseDuration(String durationString) {
    if (!RegExp(r'^[0-9]+:[0-5][0-9]$').hasMatch(durationString)) {
      throw FormatException('Invalid duration format: $durationString');
    }
    final parts = durationString.split(':');
    if (parts.length != 2) {
      throw FormatException('Invalid duration format: $durationString');
    }
    final minutes = int.tryParse(parts[0]);
    final seconds = int.tryParse(parts[1]);
    if (minutes == null || seconds == null || seconds > 59) {
      throw FormatException('Invalid duration values: $durationString');
    }
    return Duration(minutes: minutes, seconds: seconds);
  }

  static Result<TreasuresSpeech, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap.keys.any(
      (key) =>
          key != 'title' &&
          key != 'duration' &&
          key != 'speaker' &&
          key != 'source_material' &&
          key != 'book_introduction_video',
    )) {
      return .err(
        const .new('Treasures speech contains unsupported keys.'),
        .current,
      );
    }
    if (dartMap case {
      'title': final String title,
      'duration': final String durationString,
      'speaker': final String speakerName,
    }) {
      final duration = Result<Duration, FormatException>.guardSync(
        () => _parseDuration(durationString),
      );
      if (duration.isErr) {
        return .err(
          FormatException('Error parsing duration: ${duration.err}'),
          .current,
        );
      }
      if (speakerName.trim().isEmpty) {
        return .err(
          const FormatException('Speaker name cannot be empty.'),
          .current,
        );
      }
      if (title.trim().isEmpty) {
        return .err(const FormatException('Title cannot be empty.'), .current);
      }
      final sourceMaterialValue = dartMap['source_material'];
      SourceMaterial? sourceMaterial;
      if (sourceMaterialValue is Map<String, Object?>) {
        final sourceMaterialMap = sourceMaterialValue;
        final result = SourceMaterial.tryParse(sourceMaterialMap);
        if (result.isErr) {
          return .err(result.err!, .current);
        }
        sourceMaterial = result.ok;
      } else if (dartMap.containsKey('source_material')) {
        return .err(const .new('Source material must be an object.'), .current);
      }
      final videoValue = dartMap['book_introduction_video'];
      VideoReference? bookIntroductionVideo;
      if (videoValue is Map<String, Object?>) {
        final bookIntroductionVideoMap = videoValue;
        final result = VideoReference.tryParse(bookIntroductionVideoMap);
        if (result.isErr) {
          return .err(result.err!, .current);
        }
        bookIntroductionVideo = result.ok;
      } else if (dartMap.containsKey('book_introduction_video')) {
        return .err(
          const .new('Book introduction video must be an object.'),
          .current,
        );
      }
      return .ok(
        .new(
          title: title,
          duration: duration.unwrap(),
          speaker: Name(speakerName),
          sourceMaterial: sourceMaterial,
          bookIntroductionVideo: bookIntroductionVideo,
        ),
      );
    }
    return .err(
      const FormatException(
        'Map does not contain required keys for TreasuresSpeech.',
      ),
      .current,
    );
  }
}

final class const TreasuresSpiritualGems({
  required final Duration duration,
  required final Name presenter,
}) {
  static Result<TreasuresSpiritualGems, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap.keys.any((key) => key != 'duration' && key != 'presenter')) {
      return .err(
        const .new('Spiritual gems contains unsupported keys.'),
        .current,
      );
    }
    if (dartMap case {
      'duration': final String durationString,
      'presenter': final String presenterName,
    }) {
      if (presenterName.trim().isEmpty) {
        return .err(
          const .new('Spiritual gems presenter cannot be empty.'),
          .current,
        );
      }
      final durationResult = Result<Duration, FormatException>.guardSync(
        () => TreasuresSpeech._parseDuration(durationString),
      );
      if (durationResult.isErr) {
        return .err(durationResult.err!, .current);
      }
      return .ok(
        .new(duration: durationResult.ok!, presenter: Name(presenterName)),
      );
    }
    return .err(const .new('Invalid spiritual_gems schema object.'), .current);
  }
}

final class const TreasuresBibleReading({
  required final Duration duration,
  required final Name student,
}) {
  static Result<TreasuresBibleReading, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap.keys.any((key) => key != 'duration' && key != 'student')) {
      return .err(
        const .new('Treasures Bible reading contains unsupported keys.'),
        .current,
      );
    }
    if (dartMap case {
      'duration': final String durationString,
      'student': final String studentName,
    }) {
      if (studentName.trim().isEmpty) {
        return .err(
          const .new('Bible reading student cannot be empty.'),
          .current,
        );
      }
      final durationResult = Result<Duration, FormatException>.guardSync(
        () => TreasuresSpeech._parseDuration(durationString),
      );
      if (durationResult.isErr) {
        return .err(durationResult.err!, .current);
      }
      return .ok(
        .new(duration: durationResult.ok!, student: Name(studentName)),
      );
    }
    return .err(const .new('Invalid bible_reading schema object.'), .current);
  }
}
