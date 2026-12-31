import 'package:dey_dev_utils/result.dart';

final class const SourceMaterial({
  required final String publicationCode,
  required final String reference,
  final String? title,
}) {
  static Result<SourceMaterial, FormatException> tryParse(
    Map<String, dynamic> dartMap,
  ) {
    final publicationCode = dartMap['publication_code'];
    if (publicationCode is! String || publicationCode.trim().isEmpty) {
      return .err(
        const .new('SourceMaterial contains invalid publication_code value.'),
        .current,
      );
    }

    final reference = dartMap['reference'];
    if (reference is! String || reference.trim().isEmpty) {
      return .err(
        const .new('SourceMaterial contains invalid reference value.'),
        .current,
      );
    }

    final title = dartMap['title'];

    if (title is! String? || (title?.trim().isEmpty ?? false)) {
      return .err(
        const .new('SourceMaterial contains invalid title value.'),
        .current,
      );
    }

    return .ok(
      .new(
        publicationCode: publicationCode,
        reference: reference,
        title: title,
      ),
    );
  }
}

final class const VideoReference({
  required final String title,
  final Uri? uri,
}) {
  static Result<VideoReference, FormatException> tryParse(
    Map<String, dynamic> dartMap,
  ) {
    final title = dartMap['title'];
    if (title is! String || title.trim().isEmpty) {
      return .err(
        const .new('VideoReference contains invalid reference value.'),
        .current,
      );
    }

    final uri = dartMap['url'];

    if (uri is! String? || (uri?.trim().isEmpty ?? false)) {
      return .err(
        const .new('VideoReference contains invalid title value.'),
        .current,
      );
    }

    return .ok(.new(title: title, uri: uri != null ? .tryParse(uri) : null));
  }
}
