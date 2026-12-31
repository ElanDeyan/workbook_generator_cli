import 'dart:isolate';

import 'package:dey_dev_utils/result.dart';
import 'package:dey_dev_utils/trampoline.dart';
import 'package:yaml/yaml.dart';

final class const YamlDecoder() {
  FutureResult<List<Object?>, FormatException> decode(String source) async {
    try {
      final documents = await Isolate.run(
        () => loadYamlStream(source).map(_toPlain).toList(),
      );
      return .ok(documents);
    } on YamlException catch (error) {
      return .err(
        FormatException('Invalid YAML: $error'),
        .current,
      );
    }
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
