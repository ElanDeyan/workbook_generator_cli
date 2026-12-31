import 'dart:isolate';

import 'package:dey_dev_utils/result.dart';
import 'package:dey_dev_utils/trampoline.dart';
import 'package:yaml/yaml.dart';

final class const YamlParserService() {
  FutureResult<List<Map<String, Object?>>, FormatException> fromString(
    String yamlString,
  ) async {
    final yamlStream = await Isolate.run(
      () => loadYamlStream(yamlString)
          .map<Result<List<Map<String, Object?>>, FormatException>>((doc) {
            final value = _toPlain(doc);
            if (value is! Iterable<Object?>) {
              return .err(const FormatException('expected list'), .current);
            }
            if (value.any((e) => e is! Map<String, Object?>)) {
              return .err(
                const FormatException('expected list of maps'),
                .current,
              );
            }

            return .ok(value.cast<Map<String, Object?>>().toList());
          }),
    );

    final result = <Map<String, Object?>>[];
    for (final data in yamlStream) {
      switch (data) {
        case Err(:final error, :final stackTrace):
          return .err(error, stackTrace);
        case Ok(:final value):
          result.addAll(value);
      }
    }

    return .ok(result);
  }

  Object? _toPlain(Object? node) => trampoline(switch (node) {
    final YamlList yamlList => _toPlainList(yamlList),
    final YamlMap yamlMap => _toPlainMap(yamlMap),
    _ => Done(node),
  });

  Bounce<List<Object?>> _toPlainList(YamlList list) =>
      Done(list.map(_toPlain).toList());

  Bounce<Map<String, Object?>> _toPlainMap(YamlMap map) =>
      Done(map.map((k, v) => MapEntry(k.toString(), _toPlain(v))));
}
