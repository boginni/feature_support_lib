import 'dart:async';

import 'result.dart';

extension ResultStreamExtension<T> on Stream<T> {
  Stream<Result<T>> toResultStream() {
    return transform(
      StreamTransformer<T, Result<T>>.fromHandlers(
        handleData: (data, sink) => sink.add(Result.success(data)),
        handleError: (error, stackTrace, sink) =>
            sink.add(Result.failureFromCatch(error, stackTrace)),
      ),
    );
  }
}
