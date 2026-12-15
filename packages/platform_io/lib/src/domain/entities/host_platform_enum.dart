enum HostPlatformEnum {
  linux,
  windows,
  macos,
  android,
  ios,
  web,
  other;

  bool get isDesktop => this == linux || this == windows || this == macos;
}
