import 'package:test/test.dart';
import 'package:workbook_generator_core/utils/week_range_formatter.dart';

void main() {
  test('formats a week within one month', () {
    expect(
      formatPortugueseWeekRange(DateTime(2027, 1, 18)),
      '18-24 de janeiro',
    );
  });

  test('formats a week across months', () {
    expect(
      formatPortugueseWeekRange(DateTime(2027, 1, 25)),
      '25-31 de janeiro',
    );
    expect(
      formatPortugueseWeekRange(DateTime(2027, 1, 26)),
      '26 de janeiro - 1° de fevereiro',
    );
  });

  test('formats a week across years', () {
    expect(
      formatPortugueseWeekRange(DateTime(2027, 12, 27)),
      '27 de dezembro 2027 - 2 de janeiro 2028',
    );
  });
}
