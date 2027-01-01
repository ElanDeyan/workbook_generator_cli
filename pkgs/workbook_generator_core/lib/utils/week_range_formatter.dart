const _portugueseMonths = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

String formatPortugueseWeekRange(DateTime monday) {
  final sunday = monday.add(const Duration(days: 6));
  final mondayMonth = _portugueseMonths[monday.month - 1];
  final sundayMonth = _portugueseMonths[sunday.month - 1];
  final mondayDay = monday.day == 1 ? '1°' : '${monday.day}';
  final sundayDay = sunday.day == 1 ? '1°' : '${sunday.day}';

  if (monday.year == sunday.year && monday.month == sunday.month) {
    return '${monday.day}-${sunday.day} de $sundayMonth';
  }
  if (monday.year == sunday.year) {
    return '$mondayDay de $mondayMonth - $sundayDay de $sundayMonth';
  }
  return '$mondayDay de $mondayMonth ${monday.year} - '
      '$sundayDay de $sundayMonth ${sunday.year}';
}
