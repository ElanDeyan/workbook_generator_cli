part of 'meeting_week.dart';

final class RegularMeetingWeek({
  required super.workbookLink,
  required super.weekOf,
  required super.bibleReading,
  required super.songs,
  required super.prayers,
  required super.chairman,
  required super.treasuresFromGodsWord,
  required super.applyYourselfToMinistry,
  required super.christianLife,
}) extends ProgrammedMeetingWeek<RegularChristianLife> {
  @override
  SinglePersonAssignment get initialComments => .new(
    duration: const .new(minutes: 1),
    title: 'Comentários iniciais',
    name: chairman,
  );

  @override
  SinglePersonAssignment get finalComments => .new(
    title: 'Comentários finais',
    duration: const .new(minutes: 3),
    name: chairman,
  );

  @override
  bool get hasMeeting => true;

  @override
  List<Object> get assignments => [
    treasuresFromGodsWord.bibleReading,
    ...applyYourselfToMinistry.parts,
  ];

  @override
  String toString() {
    return 'RegularMeetingWeek(weekRange: $weeksMonday, '
        'bibleReading: $bibleReading, songs: $songs, '
        'prayers: $prayers, chairman: $chairman, '
        'initialComments: $initialComments, '
        'treasuresFromGodsWord: $treasuresFromGodsWord, '
        'applyYourselfToMinistry: $applyYourselfToMinistry, '
        'christianLife: $christianLife, finalComments: $finalComments)';
  }

  static Result<RegularMeetingWeek, FormatException> fromMap(
    Map<String, Object?> dartMap,
  ) {
    const requiredKeys = {
      'meeting_type',
      'week_of',
      'bible_reading',
      'chairman',
      'songs',
      'prayers',
      'treasures',
      'ministry',
      'christian_life',
    };
    if (dartMap.keys.any(
      (key) => !requiredKeys.contains(key) && key != 'workbook_url',
    )) {
      return .err(
        const .new('Regular meeting contains unsupported keys.'),
        .current,
      );
    }
    if (requiredKeys.any((key) => !dartMap.containsKey(key))) {
      return .err(
        const .new('Regular meeting is missing required keys.'),
        .current,
      );
    }
    if (dartMap case {
      'meeting_type': 'regular',
      'week_of': final String weekOfString,
      'bible_reading': final String bibleReading,
      'chairman': final String chairmanName,
      'songs': final Map<String, Object?> songsMap,
      'prayers': final Map<String, Object?> prayersMap,
      'treasures': final Map<String, Object?> treasuresMap,
      'ministry': final List<Object?> ministryMap,
      'christian_life': final Map<String, Object?> christianLifeMap,
    }) {
      final weekOfResult = MeetingWeek.parseWeekOf(weekOfString);
      if (weekOfResult.isErr) {
        return .err(weekOfResult.err!, .current);
      }
      final weekOf = weekOfResult.ok!;

      if (chairmanName.trim().isEmpty) {
        return .err(const .new('Chairman name cannot be empty.'), .current);
      }
      if (bibleReading.trim().isEmpty) {
        return .err(const .new('Bible reading cannot be empty.'), .current);
      }

      final chairman = Name(chairmanName);

      final prayersResult = MeetingPrayers.tryParse(prayersMap);
      if (prayersResult.isErr) {
        return .err(
          FormatException(
            'Error parsing meeting prayers: ${prayersResult.err}',
          ),
          .current,
        );
      }

      final songsResult = MeetingSongs.tryParse(songsMap);
      if (songsResult.isErr) {
        return .err(
          FormatException('Error parsing meeting songs: ${songsResult.err}'),
          .current,
        );
      }

      final treasuresResult = TreasuresFromGodsWord.fromSchemaMap(treasuresMap);
      if (treasuresResult.isErr) {
        return .err(
          FormatException(
            "Error parsing treasures from God's Word: ${treasuresResult.err}",
          ),
          .current,
        );
      }

      final ministryResult = ApplyYourselfToMinistry.fromSchemaMap(ministryMap);
      if (ministryResult.isErr) {
        return .err(
          FormatException(
            'Error parsing apply yourself to ministry: ${ministryResult.err}',
          ),
          .current,
        );
      }

      final christianLifeResult = RegularChristianLife.fromMap(
        christianLifeMap,
      );
      if (christianLifeResult.isErr) {
        return .err(
          FormatException(
            'Error parsing Christian life segment: ${christianLifeResult.err}',
          ),
          .current,
        );
      }

      final linkValue = dartMap['workbook_url'];
      final uriResult = linkValue == null
          ? null
          : linkValue is String
          ? Uri.tryParse(linkValue)
          : null;
      if (dartMap.containsKey('workbook_url') &&
          (linkValue == null || (uriResult == null || !uriResult.isAbsolute))) {
        return .err(
          FormatException('Invalid workbook_url: $linkValue'),
          .current,
        );
      }

      return .ok(
        RegularMeetingWeek(
          weekOf: weekOf,
          bibleReading: bibleReading,
          songs: songsResult.unwrap(),
          prayers: prayersResult.unwrap(),
          chairman: chairman,
          treasuresFromGodsWord: treasuresResult.unwrap(),
          applyYourselfToMinistry: ministryResult.unwrap(),
          christianLife: christianLifeResult.unwrap(),
          workbookLink: uriResult,
        ),
      );
    }

    return .err(
      const .new(
        'Map does not contain required keys for '
        'RegularMeetingWeek or has invalid types.',
      ),
      .current,
    );
  }
}
