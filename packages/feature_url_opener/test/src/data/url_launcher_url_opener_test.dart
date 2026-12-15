import 'package:feature_url_opener/feature_url_opener.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _FakeUrlLauncher extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final openedUrls = <String>[];
  final openedModes = <PreferredLaunchMode>[];
  bool opens = true;
  bool throws = false;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    if (throws) {
      throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    }

    openedUrls.add(url);
    openedModes.add(options.mode);

    return opens;
  }
}

void main() {
  late _FakeUrlLauncher launcher;
  const opener = UrlLauncherUrlOpener();

  setUp(() {
    launcher = _FakeUrlLauncher();
    UrlLauncherPlatform.instance = launcher;
  });

  test(
    'given a link when opened then goes to the browser outside the app',
    () async {
      final hasOpened = await opener.open(
        Uri.parse('https://example.com/terms'),
      );

      expect(hasOpened, isTrue);
      expect(launcher.openedUrls, ['https://example.com/terms']);
      expect(launcher.openedModes, [PreferredLaunchMode.externalApplication]);
    },
  );

  test('given no app for the link when opened then says so', () async {
    launcher.opens = false;

    expect(await opener.open(Uri.parse('mailto:a@b.co')), isFalse);
  });

  test('given the platform refuses when opened then says so', () async {
    launcher.throws = true;

    expect(await opener.open(Uri.parse('https://example.com')), isFalse);
  });
}
