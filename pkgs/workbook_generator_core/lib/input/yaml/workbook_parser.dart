import 'package:dey_dev_utils/result.dart';
import 'package:workbook_generator_core/domain/meeting_week/workbook.dart';
import 'package:workbook_generator_core/input/yaml/workbook_mapper.dart';
import 'package:workbook_generator_core/input/yaml/yaml_decoder.dart';

final class WorkbookParseException implements Exception {
  const WorkbookParseException({
    required this.path,
    required this.message,
  });

  final String path;
  final String message;

  @override
  String toString() => '$path: $message';
}

FutureResult<Workbook, WorkbookParseException> parseWorkbook(
  String source,
) async {
  const decoder = YamlDecoder();
  final decoded = await decoder.decode(source);
  if (decoded.isErr) {
    return .err(
      WorkbookParseException(path: 'source', message: decoded.err!.message),
      .current,
    );
  }
  const mapper = WorkbookMapper();
  final mapped = mapper.map(decoded.ok!);
  if (mapped.isErr) {
    return .err(mapped.err!, .current);
  }
  return .ok(mapped.ok!);
}
