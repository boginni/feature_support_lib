import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/contracts/url_opener.dart';

class UrlLauncherUrlOpener implements UrlOpener {
  const UrlLauncherUrlOpener();

  @override
  Future<bool> open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
