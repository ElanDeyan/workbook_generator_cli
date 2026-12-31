part of 'meeting_week.dart';

final class OverseerVisitMeetingWeek({
  required super.weekOf,
  required super.bibleReading,
  required super.songs,
  required super.prayers,
  required super.chairman,
  required super.treasuresFromGodsWord,
  required super.applyYourselfToMinistry,
  required super.christianLife,
  required super.workbookLink,
}) extends ProgrammedMeetingWeek<OverseerVisitChristianLife> {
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
    ...?applyYourselfToMinistry.schemaAssignments,
  ];

  @override
  String toShareableText({RichTextKind richTextKind = .none}) {
    final schemaMinistryAssignments =
        applyYourselfToMinistry.schemaAssignments ??
        const <SchemaMinistryPart>[];
    final buffer = StringBuffer()
      ..writeln(
        'Semana de $weeksMonday (Visita do Superintendente)'.applyBoldBy(
          richTextKind,
        ),
      )
      ..writeln()
      ..writeln(bibleReading.applyBoldBy(richTextKind))
      ..writeln()
      ..writeln(songs.first.applyBoldBy(richTextKind))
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
        for (final assignment in schemaMinistryAssignments)
          run(() {
            final title =
                '${assignment.title} '
                        '(${assignment.duration.inMinutes} min)'
                    .applyBoldBy(richTextKind);
            final names = switch (assignment.assignedTo) {
              SchemaMinistryAssignedTo(
                :final presenter,
                :final student,
                :final helper,
              ) =>
                [
                  presenter,
                  student,
                  helper,
                ].nonNulls.map((name) => name.toString()).join(' e '),
            }.applyItalicBy(richTextKind);

            return '$title - $names';
          }),
      ], '\n\n')
      ..writeln()
      ..writeln()
      ..writeln('NOSSA VIDA CRISTÃ'.applyBoldBy(richTextKind))
      ..writeln()
      ..writeln(songs[1].applyBoldBy(richTextKind))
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
      ..writeln();

    final overseerSpeechTitle =
        '${christianLife.circuitOverseerTalk.title} '
                '(${christianLife.circuitOverseerTalk.duration.inMinutes} min)'
            .applyBoldBy(richTextKind);
    final overseerName = christianLife.circuitOverseerTalk.speaker.self
        .applyItalicBy(richTextKind);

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
      ..writeln('$overseerSpeechTitle - $overseerName')
      ..writeln()
      ..writeln(songs[2].applyBoldBy(richTextKind))
      ..writeln();

    if (prayers.closing case final closing?) {
      final lastPrayerTitle = 'Oração final'.applyBoldBy(richTextKind);
      final lastPrayerName = '$closing'.applyItalicBy(richTextKind);
      buffer
        ..writeln('$lastPrayerTitle - $lastPrayerName')
        ..writeln();
    }
    buffer.writeln('$workbookLink');

    return buffer.toString();
  }

  @override
  String toString() {
    return 'OverseerVisitMeetingWeek(weekRange: $weeksMonday, '
        'bibleReading: $bibleReading, songs: $songs, prayers: $prayers, '
        'chairman: $chairman, initialComments: $initialComments, '
        'treasuresFromGodsWord: $treasuresFromGodsWord, '
        'applyYourselfToMinistry: $applyYourselfToMinistry, '
        'overseerVisitChristianLife: $christianLife, '
        'finalComments: $finalComments, link: $workbookLink)';
  }

  static Result<OverseerVisitMeetingWeek, FormatException> fromMap(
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
        const .new('Visit meeting contains unsupported keys.'),
        .current,
      );
    }
    if (requiredKeys.any((key) => !dartMap.containsKey(key))) {
      return .err(
        const .new('Visit meeting is missing required keys.'),
        .current,
      );
    }
    if (dartMap
        case {
          'meeting_type': 'circuit_overseer_visit',
          'week_of': final String weekOfString,
          'bible_reading': final String bibleReading,
          'songs': final Map<String, Object?> songsMap,
          'prayers': final Map<String, Object?> prayersMap,
          'chairman': final String chairmanName,
          'treasures': final Map<String, Object?> treasuresMap,
          'ministry': final List<Object?> ministryMap,
          'christian_life': final Map<String, Object?> christianLifeMap,
        }
        when RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(weekOfString) &&
            DateTime.tryParse(weekOfString) != null &&
            bibleReading.trim().isNotEmpty &&
            chairmanName.trim().isNotEmpty) {
      final weekOf = tz.TZDateTime.from(DateTime.parse(weekOfString), tz.UTC);
      final chairman = Name(chairmanName);

      if (songsMap.keys.any(
        (key) => key != 'opening' && key != 'middle' && key != 'closing',
      )) {
        return .err(
          const .new('Meeting songs contain unsupported keys.'),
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
      final prayersResult = MeetingPrayers.tryParseVisit(prayersMap);
      if (prayersResult.isErr) {
        return .err(
          FormatException(
            'Error parsing meeting prayers: ${prayersResult.err}',
          ),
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

      final ministryResult = ApplyYourselfToMinistry.fromSchemaMap(
        ministryMap,
        allowAuxiliaryRoom: false,
      );
      if (ministryResult.isErr) {
        return .err(
          FormatException(
            'Error parsing apply yourself to ministry: ${ministryResult.err}',
          ),
          .current,
        );
      }

      final christianLifeResult = OverseerVisitChristianLife.fromMap(
        christianLifeMap,
      );
      if (christianLifeResult.isErr) {
        return .err(
          FormatException(
            'Error parsing Overseer visit Christian life segment: ${christianLifeResult.err}',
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
        OverseerVisitMeetingWeek(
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
        'Map does not contain required keys for VisitMeetingWeek or has invalid types.',
      ),
      .current,
    );
  }
}
