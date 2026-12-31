import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/meeting_week/assignments/assignment.dart';
import 'package:workbook_generator_core/domain/meeting_week/source_material.dart';
import 'package:workbook_generator_core/domain/shared/name.dart';

final class const TreasuresFromGodsWord({
  required final SinglePersonAssignment speech,
  required final SinglePersonAssignment spiritualGems,
  required final BibleReadingAssignment bibleReading,
}) {
  @override
  String toString() {
    return 'TreasuresFromGodsWord(speech: $speech, spiritualGems: $spiritualGems, bibleReading: $bibleReading)';
  }

  static Result<TreasuresFromGodsWord, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap case {
      'speech': final Map<String, Object?> speechMap,
      'spiritual_gems': final Map<String, Object?> spiritualGemsMap,
      'bible_reading': final Map<String, Object?> bibleReadingMap,
    }) {
      final speechResult = SinglePersonAssignment.fromMap(speechMap);
      final spiritualGemsResult = SinglePersonAssignment.fromMap(
        spiritualGemsMap,
      );
      final bibleReadingResult = BibleReadingAssignment.fromMap(
        bibleReadingMap,
      );

      if (speechResult.isErr) {
        return .err(
          .new('Error parsing speech assignment: ${speechResult.err}'),
          .current,
        );
      }
      if (spiritualGemsResult.isErr) {
        return .err(
          .new(
            'Error parsing spiritual gems assignment: ${spiritualGemsResult.err}',
          ),
          .current,
        );
      }
      if (bibleReadingResult.isErr) {
        return .err(
          .new(
            'Error parsing Bible reading assignment: ${bibleReadingResult.err}',
          ),
          .current,
        );
      }

      return .ok(
        .new(
          speech: speechResult.ok!,
          spiritualGems: spiritualGemsResult.ok!,
          bibleReading: bibleReadingResult.ok!,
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
}

final class const TreasuresSpeech({
  required final String title,
  required final Duration duration,
  required final Name speaker,
  final SourceMaterial? sourceMaterial,
  final VideoReference? bookIntroductionVideo,
}) {
  static Duration _parseDuration(String durationString) {
    final parts = durationString.split(':');
    if (parts.length != 2) {
      throw FormatException('Invalid duration format: $durationString');
    }
    final minutes = int.tryParse(parts[0]);
    final seconds = int.tryParse(parts[1]);
    if (minutes == null || seconds == null) {
      throw FormatException('Invalid duration values: $durationString');
    }
    return Duration(minutes: minutes, seconds: seconds);
  }

  static Result<TreasuresSpeech, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    if (dartMap case {
      'title': final String title,
      'duration': final String durationString,
      'speaker': final String speakerName,
      'source_material': final Map<String, Object?>? sourceMaterialMap?,
      'book_introduction_video':
          final Map<String, Object?>? bookIntroductionVideoMap?,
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
      final speaker = Name(speakerName);

      if (title.trim().isEmpty) {
        return .err(const FormatException('Title cannot be empty.'), .current);
      }

      SourceMaterial? sourceMaterial;
      if (sourceMaterialMap != null) {
        final sourceMaterialResult = SourceMaterial.tryParse(sourceMaterialMap);
        if (sourceMaterialResult.isErr) {
          return .err(
            FormatException(
              'Error parsing source material: ${sourceMaterialResult.err}',
            ),
            .current,
          );
        }
        sourceMaterial = sourceMaterialResult.ok;
      }

      VideoReference? bookIntroductionVideo;
      if (bookIntroductionVideoMap != null) {
        final videoResult = VideoReference.tryParse(bookIntroductionVideoMap);
        if (videoResult.isErr) {
          return .err(
            FormatException(
              'Error parsing book introduction video: ${videoResult.err}',
            ),
            .current,
          );
        }
        bookIntroductionVideo = videoResult.ok;
      }

      return .ok(
        .new(
          title: title,
          duration: duration.unwrap(),
          speaker: speaker,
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

  @override
  String toString() {
    return 'TreasuresSpeech(title: $title, duration: $duration, speaker: $speaker, sourceMaterial: $sourceMaterial, bookIntroductionVideo: $bookIntroductionVideo)';
  }
}
