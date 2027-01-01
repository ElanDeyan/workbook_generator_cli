import 'package:dey_dev_utils/scope.dart';
import 'package:workbook_generator_core/domain/meeting_week/meeting_week.dart';
import 'package:workbook_generator_core/domain/meeting_week/ministry.dart';
import 'package:workbook_generator_core/utils/rich_text_utils.dart';
import 'package:workbook_generator_core/utils/week_range_formatter.dart';

String generatePlainText(
  MeetingWeek week, {
  RichTextKind richTextKind = .none,
}) => switch (week) {
  RegularMeetingWeek() => _regular(week, richTextKind),
  OverseerVisitMeetingWeek() => _overseerVisit(week, richTextKind),
  NoMeetingWeek() => _noMeeting(week, richTextKind),
};

String _regular(RegularMeetingWeek week, RichTextKind richTextKind) {
  final ministryParts = week.applyYourselfToMinistry.parts;
  final buffer = StringBuffer()
    ..writeln(
      'Semana de ${formatPortugueseWeekRange(week.weekOf)}'.applyBoldBy(
        richTextKind,
      ),
    )
    ..writeln()
    ..writeln(week.bibleReading.applyBoldBy(richTextKind))
    ..writeln()
    ..writeln(week.songs.opening.applyBoldBy(richTextKind))
    ..writeln();
  final chairmanTitle =
      'Presidente e ${week.initialComments.title} '
              '(${week.initialComments.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final chairmanNames = '${week.initialComments.name}'.applyItalicBy(
    richTextKind,
  );

  buffer
    ..writeln('$chairmanTitle - $chairmanNames')
    ..writeln()
    ..writeln('TESOUROS DA PALAVRA DE DEUS'.applyBoldBy(richTextKind))
    ..writeln();

  final treasuresSpeechTitle =
      '${week.treasuresFromGodsWord.speech.title} '
              '(${week.treasuresFromGodsWord.speech.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final treasuresSpeechName = '${week.treasuresFromGodsWord.speech.speaker}'
      .applyItalicBy(richTextKind);

  buffer
    ..writeln('$treasuresSpeechTitle - $treasuresSpeechName')
    ..writeln();

  final spiritualGemsTitle =
      '2. ${week.treasuresFromGodsWord.spiritualGems.title} '
              '(${week.treasuresFromGodsWord.spiritualGems.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final spiritualGemsName = '${week.treasuresFromGodsWord.spiritualGems.name}'
      .applyItalicBy(richTextKind);

  buffer
    ..writeln('$spiritualGemsTitle - $spiritualGemsName')
    ..writeln();

  final bibleReadingTitle =
      '3. ${week.treasuresFromGodsWord.bibleReading.title} '
              '(${week.treasuresFromGodsWord.bibleReading.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final bibleReadingName = '${week.treasuresFromGodsWord.bibleReading.reader}'
      .applyItalicBy(richTextKind);

  buffer
    ..writeln('$bibleReadingTitle - $bibleReadingName')
    ..writeln()
    ..writeln('FAÇA SEU MELHOR NO MINISTÉRIO'.applyBoldBy(richTextKind))
    ..writeln()
    ..writeAll([
      for (final assignment in ministryParts)
        run(() {
          final title =
              '${assignment.title} '
                      '(${assignment.duration.inMinutes} min)'
                  .applyBoldBy(richTextKind);
          final names = switch (assignment.assignedTo) {
            ConsiderationMinistryParticipants(:final presenter) =>
              presenter.toString(),
            DiscourseMinistryParticipants(:final student) => student.toString(),
            DemonstrationMinistryParticipants(:final student, :final helper) =>
              '$student e $helper',
          }.applyItalicBy(richTextKind);
          return '$title - $names';
        }),
    ], '\n\n')
    ..writeln()
    ..writeln()
    ..writeln('NOSSA VIDA CRISTÃ'.applyBoldBy(richTextKind))
    ..writeln()
    ..writeln(week.songs.middle.applyBoldBy(richTextKind))
    ..writeln()
    ..writeAll([
      for (final part in week.christianLife.initialParts)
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
            '${week.christianLife.congregationStudy.title} '
                    '(${week.christianLife.congregationStudy.duration.inMinutes} min)'
                .applyBoldBy(richTextKind);
        final conductor = week.christianLife.congregationStudy.conductor.self
            .applyItalicBy(richTextKind);
        final reader = week.christianLife.congregationStudy.reader.self
            .applyItalicBy(richTextKind);
        return '$title - Dirigente: $conductor | Leitor: $reader';
      }),
    )
    ..writeln();

  final finalCommentsTitle =
      '${week.finalComments.title} '
              '(${week.finalComments.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final finalCommentsName = '${week.finalComments.name}'.applyItalicBy(
    richTextKind,
  );
  buffer
    ..writeln('$finalCommentsTitle - $finalCommentsName')
    ..writeln()
    ..writeln(week.songs.closing.applyBoldBy(richTextKind))
    ..writeln();

  final lastPrayerTitle = 'Oração final'.applyBoldBy(richTextKind);
  final lastPrayerName = '${week.prayers.closing}'.applyItalicBy(richTextKind);
  buffer
    ..writeln('$lastPrayerTitle - $lastPrayerName')
    ..writeln()
    ..writeln('${week.workbookLink}');
  return buffer.toString();
}

String _overseerVisit(
  OverseerVisitMeetingWeek week,
  RichTextKind richTextKind,
) {
  final ministryParts = week.applyYourselfToMinistry.parts;
  final buffer = StringBuffer()
    ..writeln(
      'Semana de ${formatPortugueseWeekRange(week.weekOf)} '
              '(Visita do Superintendente)'
          .applyBoldBy(richTextKind),
    )
    ..writeln()
    ..writeln(week.bibleReading.applyBoldBy(richTextKind))
    ..writeln()
    ..writeln(week.songs.first.applyBoldBy(richTextKind))
    ..writeln();
  final chairmanTitle =
      'Presidente e ${week.initialComments.title} '
              '(${week.initialComments.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final chairmanNames = '${week.initialComments.name}'.applyItalicBy(
    richTextKind,
  );
  buffer
    ..writeln('$chairmanTitle - $chairmanNames')
    ..writeln()
    ..writeln('TESOUROS DA PALAVRA DE DEUS'.applyBoldBy(richTextKind))
    ..writeln();

  final treasuresSpeechTitle =
      '${week.treasuresFromGodsWord.speech.title} '
              '(${week.treasuresFromGodsWord.speech.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final treasuresSpeechName = '${week.treasuresFromGodsWord.speech.speaker}'
      .applyItalicBy(richTextKind);
  buffer
    ..writeln('$treasuresSpeechTitle - $treasuresSpeechName')
    ..writeln();

  final spiritualGemsTitle =
      '2. ${week.treasuresFromGodsWord.spiritualGems.title} '
              '(${week.treasuresFromGodsWord.spiritualGems.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final spiritualGemsName = '${week.treasuresFromGodsWord.spiritualGems.name}'
      .applyItalicBy(richTextKind);
  buffer
    ..writeln('$spiritualGemsTitle - $spiritualGemsName')
    ..writeln();

  final bibleReadingTitle =
      '3. ${week.treasuresFromGodsWord.bibleReading.title} '
              '(${week.treasuresFromGodsWord.bibleReading.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final bibleReadingName = '${week.treasuresFromGodsWord.bibleReading.reader}'
      .applyItalicBy(richTextKind);
  buffer
    ..writeln('$bibleReadingTitle - $bibleReadingName')
    ..writeln()
    ..writeln('FAÇA SEU MELHOR NO MINISTÉRIO'.applyBoldBy(richTextKind))
    ..writeln()
    ..writeAll([
      for (final assignment in ministryParts)
        run(() {
          final title =
              '${assignment.title} '
                      '(${assignment.duration.inMinutes} min)'
                  .applyBoldBy(richTextKind);
          final names = switch (assignment.assignedTo) {
            ConsiderationMinistryParticipants(:final presenter) =>
              presenter.toString(),
            DiscourseMinistryParticipants(:final student) => student.toString(),
            DemonstrationMinistryParticipants(:final student, :final helper) =>
              '$student e $helper',
          }.applyItalicBy(richTextKind);
          return '$title - $names';
        }),
    ], '\n\n')
    ..writeln()
    ..writeln()
    ..writeln('NOSSA VIDA CRISTÃ'.applyBoldBy(richTextKind))
    ..writeln()
    ..writeln(week.songs[1].applyBoldBy(richTextKind))
    ..writeln()
    ..writeAll([
      for (final part in week.christianLife.initialParts)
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
      '${week.christianLife.circuitOverseerTalk.title} '
              '(${week.christianLife.circuitOverseerTalk.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final overseerName = week.christianLife.circuitOverseerTalk.speaker.self
      .applyItalicBy(richTextKind);
  final finalCommentsTitle =
      '${week.finalComments.title} '
              '(${week.finalComments.duration.inMinutes} min)'
          .applyBoldBy(richTextKind);
  final finalCommentsName = '${week.finalComments.name}'.applyItalicBy(
    richTextKind,
  );
  buffer
    ..writeln('$finalCommentsTitle - $finalCommentsName')
    ..writeln()
    ..writeln('$overseerSpeechTitle - $overseerName')
    ..writeln()
    ..writeln(week.songs[2].applyBoldBy(richTextKind))
    ..writeln();

  if (week.prayers.closing case final closing?) {
    final lastPrayerTitle = 'Oração final'.applyBoldBy(richTextKind);
    final lastPrayerName = '$closing'.applyItalicBy(richTextKind);
    buffer
      ..writeln('$lastPrayerTitle - $lastPrayerName')
      ..writeln();
  }
  buffer.writeln('${week.workbookLink}');
  return buffer.toString();
}

String _noMeeting(NoMeetingWeek week, RichTextKind richTextKind) {
  final buffer = StringBuffer()
    ..writeln(
      'Semana de ${formatPortugueseWeekRange(week.weekOf)}'.applyBoldBy(
        richTextKind,
      ),
    )
    ..writeln();
  if (week.bibleReading != null) {
    buffer
      ..writeln(week.bibleReading?.applyBoldBy(richTextKind))
      ..writeln();
  }
  buffer
    ..writeln(week.reason.schemaValue.applyBoldBy(richTextKind))
    ..writeln();
  if (week.notes != null) {
    buffer
      ..writeln(week.notes?.applyBoldBy(richTextKind))
      ..writeln();
  }
  if (week.workbookLink != null) {
    buffer
      ..writeln(
        'Link: ${week.workbookLink.toString().applyBoldBy(richTextKind)}',
      )
      ..writeln();
  }
  return buffer.toString();
}
