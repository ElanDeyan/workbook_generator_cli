import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/meeting_week/workbook.dart';

abstract interface class const ParserService() {
  Future<Result<Workbook, FormatException>> fromString(String rawString);
}
