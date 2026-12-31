import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:workbook_generator_core/domain/meeting_week/assignments/assignment.dart';
import 'package:workbook_generator_core/domain/meeting_week/christian_life.dart';
import 'package:workbook_generator_core/protocols/icon_provider.dart';
import 'package:workbook_generator_core/protocols/pdf_presenter.dart';
import 'package:workbook_generator_core/services/pdf_generator.dart';

final class const ChristianLifePresenter({
  required final pw.Widget finalCommentsWidget,
  required final String midMeetingSong,
  required final ChristianLife _christianLife,
}) implements PdfPresenter {
  @override
  PdfColor get iconAccentColor => .fromHex('#BF2F14');

  @override
  PdfColor get textAccentColor => .fromHex('#942926');

  @override
  pw.Widget toPdfWidget({
    required IconProvider iconProvider,
    FontFileBytes? fontFileBytes,
  }) {
    final sectionTitle = pw.Row(
      children: [
        pw.SizedBox.square(
          dimension: 18,
          child: pw.DecoratedBox(
            decoration: pw.BoxDecoration(color: textAccentColor),
            child: pw.SvgImage(
              svg: iconProvider.emojiPeopleIcon.readAsStringSync(),
            ),
          ),
        ),
        pw.SizedBox(width: 5),
        pw.Text(
          'NOSSA VIDA CRISTÃ',
          style: .new(color: textAccentColor, fontWeight: .bold, fontSize: 20),
          softWrap: true,
        ),
      ],
    );

    final lastPartRender = switch (_christianLife) {
      OverseerVisitChristianLife(:final circuitOverseerTalk) =>
        _assignmentBuilder(
          SinglePersonAssignment(
            title: circuitOverseerTalk.title,
            duration: circuitOverseerTalk.duration,
            name: circuitOverseerTalk.speaker,
          ),
        ),
      RegularChristianLife(:final congregationStudy) => pw.RichText(
        text: pw.TextSpan(
          children: [
            pw.TextSpan(
              text: congregationStudy.title,
              style: .new(color: textAccentColor, fontWeight: .bold),
            ),
            const pw.TextSpan(text: ' '),
            pw.TextSpan(text: '(${congregationStudy.duration.inMinutes} min)'),
            const pw.TextSpan(text: ' - '),
            const pw.TextSpan(
              text: 'Dirigente: ',
              style: .new(fontWeight: .bold),
            ),
            pw.TextSpan(
              text: '${congregationStudy.conductor}',
              style: const .new(fontStyle: .italic),
            ),
            const pw.TextSpan(
              text: ' | ',
              style: .new(fontWeight: .bold),
            ),
            const pw.TextSpan(
              text: 'Leitor: ',
              style: .new(fontWeight: .bold),
            ),
            pw.TextSpan(
              text: '${congregationStudy.reader}',
              style: const .new(fontStyle: .italic),
            ),
          ],
          style: const .new(fontSize: 14),
        ),
      ),
    };

    final musicNoteSvgImage = pw.SvgImage(
      svg: iconProvider.musicNoteIcon.readAsStringSync(),
      colorFilter: PdfColors.black,
      width: 12,
      height: 12,
    );

    final midweekSongRender = pw.Row(
      mainAxisSize: .min,
      children: [
        musicNoteSvgImage,
        pw.SizedBox(width: 2),
        pw.Text(
          midMeetingSong,
          style: const .new(fontWeight: .bold, fontSize: 12),
        ),
      ],
    );

    return pw.Column(
      mainAxisSize: .min,
      crossAxisAlignment: .start,
      children: [
        sectionTitle,
        pw.Divider(),
        midweekSongRender,
        for (final part in _christianLife.parts)
          _christianLifePartBuilder(part),
        ...switch (_christianLife) {
          OverseerVisitChristianLife() => [
            finalCommentsWidget,
            pw.SizedBox(height: 8),
            lastPartRender,
          ],
          RegularChristianLife() => [
            lastPartRender,
            pw.SizedBox(height: 8),
            finalCommentsWidget,
          ],
        },
      ],
    );
  }

  pw.Widget _christianLifePartBuilder(ChristianLifePart part) {
    final interviewees = part.interviewees.map((name) => name.self).join(' e ');
    return pw.Column(
      mainAxisSize: .min,
      children: [
        pw.RichText(
          text: pw.TextSpan(
            children: [
              pw.TextSpan(
                text: part.title,
                style: .new(color: textAccentColor, fontWeight: .bold),
              ),
              const pw.TextSpan(text: ' '),
              pw.TextSpan(text: '(${part.duration.inMinutes} min)'),
              const pw.TextSpan(text: ' - '),
              pw.TextSpan(
                text: part.presenter.self,
                style: const .new(fontStyle: .italic),
              ),
              if (interviewees.isNotEmpty)
                pw.TextSpan(text: ' | $interviewees'),
              if (part.notes case final notes?) pw.TextSpan(text: ' | $notes'),
            ],
            style: const .new(fontSize: 14),
          ),
        ),
        pw.SizedBox(height: 8),
      ],
    );
  }

  pw.Widget _assignmentBuilder(Assignment assignment) {
    return pw.Column(
      mainAxisSize: .min,
      children: [
        pw.RichText(
          text: pw.TextSpan(
            children: [
              pw.TextSpan(
                text: assignment.title,
                style: .new(color: textAccentColor, fontWeight: .bold),
              ),
              const pw.TextSpan(text: ' '),
              pw.TextSpan(text: '(${assignment.duration.inMinutes} min)'),
              const pw.TextSpan(text: ' - '),
              switch (assignment) {
                MinistryAssignment(:final names) => pw.TextSpan(
                  text: names.join(' e '),
                  style: const .new(fontStyle: .italic),
                ),
                BibleReadingAssignment(:final reader) => pw.TextSpan(
                  text: reader.self,
                  style: const .new(fontStyle: .italic),
                ),
                SinglePersonAssignment(:final name) => pw.TextSpan(
                  text: name.self,
                  style: const .new(fontStyle: .italic),
                ),
              },
            ],
            style: const .new(fontSize: 14),
          ),
        ),
        pw.SizedBox(height: 8),
      ],
    );
  }
}
