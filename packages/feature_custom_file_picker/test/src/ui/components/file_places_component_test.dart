import 'package:feature_custom_file_picker/feature_custom_file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('given names and no texts '
      'when the places are drawn '
      'then named kinds show their name and the others their folder', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FilePlacesComponent(
          places: const [
            FilePlaceEntity(path: '/home/ana', kind: FilePlaceKindEnum.home),
            FilePlaceEntity(path: '/mnt/data', kind: FilePlaceKindEnum.device),
          ],
          folder: '',
          names: const {FilePlaceKindEnum.home: 'Home'},
          onOpen: (_) {},
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('data'), findsOneWidget);
  });
}
