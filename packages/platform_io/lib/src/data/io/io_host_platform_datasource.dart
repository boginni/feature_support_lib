import 'dart:io';

import '../../domain/contracts/host_platform_datasource.dart';
import '../../domain/entities/host_platform_enum.dart';

class IoHostPlatformDatasource implements HostPlatformDatasource {
  const IoHostPlatformDatasource();

  @override
  HostPlatformEnum get platform {
    if (Platform.isLinux) {
      return HostPlatformEnum.linux;
    }

    if (Platform.isWindows) {
      return HostPlatformEnum.windows;
    }

    if (Platform.isMacOS) {
      return HostPlatformEnum.macos;
    }

    if (Platform.isAndroid) {
      return HostPlatformEnum.android;
    }

    if (Platform.isIOS) {
      return HostPlatformEnum.ios;
    }

    return HostPlatformEnum.other;
  }

  @override
  Map<String, String> get environment => Platform.environment;

  @override
  String get pathSeparator => Platform.pathSeparator;

  @override
  String? get homeFolder =>
      Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];

  @override
  String? get temporaryFolder => Directory.systemTemp.path;
}
