import '../../data/this_platform.dart'
    if (dart.library.io) '../../data/io/this_platform_io.dart'
    if (dart.library.js_interop) '../../data/web/this_platform_web.dart'
    as this_platform;
import '../entities/host_platform_enum.dart';

abstract interface class HostPlatformDatasource {
  static HostPlatformDatasource forThisPlatform() =>
      this_platform.hostPlatform();

  HostPlatformEnum get platform;

  /// Empty where there is none, as on the web.
  Map<String, String> get environment;

  String get pathSeparator;

  /// HOME, else USERPROFILE; null where there is no home folder.
  String? get homeFolder;

  /// Null where there is none.
  String? get temporaryFolder;
}
