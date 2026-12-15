import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const folder = FileEntryEntity(
    path: '/home/music',
    name: 'music',
    isFolder: true,
    size: 5000,
  );
  const file = FileEntryEntity(
    path: '/home/a.mid',
    name: 'a.mid',
    isFolder: false,
    size: 2000,
  );

  Future<void> pump(
    WidgetTester tester, {
    String? Function(FileEntryEntity entry)? sizeLabel,
  }) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FileEntriesComponent(
            entries: const [folder, file],
            isSelected: (_) => false,
            plugins: const [],
            scroll: scroll,
            several: false,
            onSelect: (_) {},
            onToggle: (_) {},
            onActivate: (_) {},
            sizeLabel: sizeLabel,
          ),
        ),
      ),
    );
  }

  testWidgets('given no size label '
      'when the rows are drawn '
      'then only files show a size', (tester) async {
    await pump(tester);

    expect(find.text('2.0 kB'), findsOneWidget);
    expect(find.text('5.0 kB'), findsNothing);
  });

  testWidgets('given a size label '
      'when the rows are drawn '
      'then folders and files show it', (tester) async {
    await pump(tester, sizeLabel: (entry) => 'weighs ${entry.size}');

    expect(find.text('weighs 5000'), findsOneWidget);
    expect(find.text('weighs 2000'), findsOneWidget);
    expect(find.text('2.0 kB'), findsNothing);
  });
}
