import 'dart:io';

import 'package:test/test.dart';
import 'package:workbook_generator_core/input/yaml/workbook_parser.dart';
import 'package:workbook_generator_core/presentation/plain_text_generator.dart';

void main() {
  test('preserves regular, visit, and no-meeting text headings', () async {
    final source = File('../../data/workbook_examples.proposed.v2.yaml')
        .readAsStringSync();
    final parsed = await parseWorkbook(source);
    expect(parsed.isErr, isFalse, reason: '${parsed.err}');

    final regular = parsed.ok!.meetingWeeks.first;
    final visit = parsed.ok!.meetingWeeks.elementAt(1);
    final noMeeting = parsed.ok!.meetingWeeks.elementAt(2);

    expect(generatePlainText(regular), contains('TESOUROS DA PALAVRA DE DEUS'));
    expect(
      generatePlainText(regular),
      contains('FAÇA SEU MELHOR NO MINISTÉRIO'),
    );
    expect(generatePlainText(regular), contains('NOSSA VIDA CRISTÃ'));
    expect(generatePlainText(regular), contains('2. Joias espirituais'));
    expect(generatePlainText(regular), contains('3. Leitura da Bíblia'));
    expect(generatePlainText(visit), contains('Visita do Superintendente'));
    expect(generatePlainText(visit), contains('2. Joias espirituais'));
    expect(generatePlainText(visit), contains('3. Leitura da Bíblia'));
    expect(generatePlainText(noMeeting), contains('assembly_or_convention'));
    expect(generatePlainText(regular), contains('Semana de 4-10 de janeiro'));
  });

  test('preserves no-meeting optional notes and Bible reading', () async {
    final parsed = await parseWorkbook('''
- meeting_type: no_meeting
  week_of: "2027-02-15"
  reason: assembly_or_convention
  bible_reading: "JEREMIAS 36-38"
  notes: "Semana da assembleia de circuito."
''');
    expect(parsed.isErr, isFalse, reason: '${parsed.err}');

    final text = generatePlainText(parsed.ok!.meetingWeeks.single);

    expect(text, contains('JEREMIAS 36-38'));
    expect(text, contains('Semana da assembleia de circuito.'));
  });
}
