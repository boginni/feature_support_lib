import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:test/test.dart' hide TestFailure;

void main() {
  test(
    'given a stream with data and an error '
    'when toResultStream is listened '
    'then emits a success and a failure without closing on the error',
    () async {
      final controller = StreamController<int>();

      final results = controller.stream.toResultStream().toList();

      controller
        ..add(1)
        ..addError(const TestFailure())
        ..add(2);
      await controller.close();

      final emitted = await results;

      expect(emitted.length, 3);
      expect(emitted[0].success, 1);
      expect(emitted[1].failure, isA<TestFailure>());
      expect(emitted[2].success, 2);
    },
  );
}
