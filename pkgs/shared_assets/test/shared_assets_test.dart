import 'package:shared_assets/shared_assets.dart';
import 'package:test/test.dart';

void main() {
  test('contains embedded PDF assets', () {
    expect(SharedAssets.fontFileBytes, isNotEmpty);
    expect(SharedAssets.diamondIconSvg, contains('<svg'));
    expect(SharedAssets.emojiPeopleIconSvg, contains('<svg'));
    expect(SharedAssets.musicNoteIconSvg, contains('<svg'));
    expect(SharedAssets.wheatIconSvg, contains('<svg'));
  });
}
