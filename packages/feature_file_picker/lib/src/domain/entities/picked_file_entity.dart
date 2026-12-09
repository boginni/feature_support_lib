class PickedFileEntity {
  const PickedFileEntity({required this.path, required this.name});

  final String path;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is PickedFileEntity && other.path == path && other.name == name;

  @override
  int get hashCode => Object.hash(path, name);
}
