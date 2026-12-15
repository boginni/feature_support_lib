class LocalFileException implements Exception {
  const LocalFileException(this.message, {this.path});

  final String message;
  final String? path;

  @override
  String toString() => path == null
      ? 'LocalFileException: $message'
      : 'LocalFileException: $message, path = $path';
}
