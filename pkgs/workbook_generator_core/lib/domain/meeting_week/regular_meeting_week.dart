part of 'meeting_week.dart';

final class const RegularMeetingWeek({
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
  List<Assignment> get assignments => [
    treasuresFromGodsWord.bibleReading,
    ...applyYourselfToMinistry.assignments,
  ];

  @override
  String toShareableText({RichTextKind richTextKind = .none}) {
    final buffer = StringBuffer()
      ..writeln('Semana de $weeksMonday'.applyBoldBy(richTextKind))
      ..writeln()
      ..writeln(bibleReading.applyBoldBy(richTextKind))
      ..writeln()
      ..writeln(songs.opening.applyBoldBy(richTextKind))
      ..writeln();
    final chairmanTitle =
        'Presidente e ${initialComments.title} '
                '(${initialComments.duration.inMinutes} min)'
            .applyBoldBy(richTextKind);
    final chairmanNames = '${initialComments.name}'.applyItalicBy(richTextKind);

    buffer
      ..writeln('$chairmanTitle - $chairmanNames')
      ..writeln()
      ..writeln('TESOUROS DA PALAVRA DE DEUS'.applyBoldBy(richTextKind))
      ..writeln();

    final treasuresSpeechTitle =
        '${treasuresFromGodsWord.speech.title} '
                '(${treasuresFromGodsWord.speech.duration.inMinutes} min)'
            .applyBoldBy(richTextKind);
    final treasuresSpeechName = '${treasuresFromGodsWord.speech.name}'
        .applyItalicBy(richTextKind);

    buffer
      ..writeln('$treasuresSpeechTitle - $treasuresSpeechName')
      ..writeln();

    final spiritualGemsTitle =
        '${treasuresFromGodsWord.spiritualGems.title} '
                '(${treasuresFromGodsWord.spiritualGems.duration.inMinutes} min)'
            .applyBoldBy(richTextKind);
    final spiritualGemsName = '${treasuresFromGodsWord.spiritualGems.name}'
        .applyItalicBy(richTextKind);

    buffer
      ..writeln('$spiritualGemsTitle - $spiritualGemsName')
      ..writeln();

    final bibleReadingTitle =
        '${treasuresFromGodsWord.bibleReading.title} '
                '(${treasuresFromGodsWord.bibleReading.duration.inMinutes} min)'
            .applyBoldBy(richTextKind);

    final bibleReadingName = '${treasuresFromGodsWord.bibleReading.reader}'
        .applyItalicBy(richTextKind);

    buffer
      ..writeln('$bibleReadingTitle - $bibleReadingName')
      ..writeln()
      ..writeln('FAÇA SEU MELHOR NO MINISTÉRIO'.applyBoldBy(richTextKind))
      ..writeln()
      ..writeAll([
        for (final assignment in applyYourselfToMinistry.assignments)
          run(() {
            final title =
                '${assignment.title} '
                        '(${assignment.duration.inMinutes} min)'
                    .applyBoldBy(richTextKind);
            final names = assignment.names
                .map((name) => name.toString())
                .join(' e ')
                .applyItalicBy(richTextKind);

            return '$title - $names';
          }),
      ], '\n\n')
      ..writeln()
      ..writeln()
      ..writeln('NOSSA VIDA CRISTÃ'.applyBoldBy(richTextKind))
      ..writeln()
      ..writeln(songs.middle.applyBoldBy(richTextKind))
      ..writeln()
      ..writeAll([
        for (final part in christianLife.initialParts)
          run(() {
            final title =
                '${part.title} '
                        '(${part.duration.inMinutes} min)'
                    .applyBoldBy(richTextKind);
            final name = part.name.self.applyItalicBy(richTextKind);

            return '$title - $name';
          }),
      ], '\n\n')
      ..writeln()
      ..writeln()
      ..writeln(
        run(() {
          final title =
              '${christianLife.congregationStudy.title} '
                      '(${christianLife.congregationStudy.duration.inMinutes} min)'
                  .applyBoldBy(richTextKind);
          final conductor = christianLife.congregationStudy.conductor.self
              .applyItalicBy(richTextKind);

          final reader = christianLife.congregationStudy.reader.self
              .applyItalicBy(richTextKind);

          return '$title - Dirigente: $conductor | Leitor: $reader';
        }),
      )
      ..writeln();

    final finalCommentsTitle =
        '${finalComments.title} '
                '(${finalComments.duration.inMinutes} min)'
            .applyBoldBy(richTextKind);
    final finalCommentsName = '${finalComments.name}'.applyItalicBy(
      richTextKind,
    );

    buffer
      ..writeln('$finalCommentsTitle - $finalCommentsName')
      ..writeln()
      ..writeln(songs.closing.applyBoldBy(richTextKind))
      ..writeln();

    final lastPrayerTitle = 'Oração final'.applyBoldBy(richTextKind);

    final lastPrayerName = '${prayers.closing}'.applyItalicBy(richTextKind);

    buffer
      ..writeln('$lastPrayerTitle - $lastPrayerName')
      ..writeln()
      ..writeln('$workbookLink');

    return buffer.toString();
  }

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
      final weekOf = DateTime.tryParse(weekOfString)
          ?.let((date) => tz.TZDateTime.from(date, tz.UTC));
      if (weekOf == null) {
        return .err(
          FormatException('Invalid week_of value: $weekOfString'),
          .current,
        );
      }

      if (chairmanName.trim().isEmpty) {
        return .err(const .new('Chairman name cannot be empty.'), .current);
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

      final treasuresResult = TreasuresFromGodsWord.fromMap(treasuresMap);
      if (treasuresResult.isErr) {
        return .err(
          FormatException(
            "Error parsing treasures from God's Word: ${treasuresResult.err}",
          ),
          .current,
        );
      }

      final ministryResult = ApplyYourselfToMinistry.fromMap(
        ministryMap.whereType<Map<String, Object?>>().toList(),
      );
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

      final linkResult = dartMap['workbook_url']?.let((value) {
        if (value is String) {
          return value
                  .trim()
                  .takeIfLazy((self) => self.isNotEmpty)
                  ?.let(Uri.tryParse)
                  ?.let(Ok<Uri, FormatException>.new) ??
              Err<Uri, FormatException>(
                FormatException('Invalid workbook_url: $value'),
                .current,
              );
        }

        return Err<Uri, FormatException>(
          const FormatException('workbook_url must be a string.'),
          .current,
        );
      });
      if (linkResult case Err<Uri, FormatException>(
        :final error,
        :final stackTrace,
      )) {
        return .err(error, stackTrace);
      }

      return .ok(
        RegularMeetingWeek(
          weekOf: .from(weekOf, tz.UTC),
          bibleReading: bibleReading,
          songs: songsResult.unwrap(),
          prayers: prayersResult.unwrap(),
          chairman: chairman,
          treasuresFromGodsWord: treasuresResult.unwrap(),
          applyYourselfToMinistry: ministryResult.unwrap(),
          christianLife: christianLifeResult.unwrap(),
          workbookLink: linkResult?.unwrap(),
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
