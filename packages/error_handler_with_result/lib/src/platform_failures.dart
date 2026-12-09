import 'failure.dart';

class UnsupportedPlatformFailure extends Failure {
  const UnsupportedPlatformFailure(this.feature, super.stackTrace);

  final String feature;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'UnsupportedPlatformFailure: $feature';
}

class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure(
    this.permission,
    super.stackTrace, {
    this.isPermanent = false,
  });

  final String permission;

  final bool isPermanent;

  @override
  bool get isFatal => false;

  @override
  String toString() =>
      'PermissionDeniedFailure: $permission${isPermanent ? ' (permanent)' : ''}';
}
