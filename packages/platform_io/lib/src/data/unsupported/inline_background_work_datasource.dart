import 'dart:async';

import '../../domain/contracts/background_work_datasource.dart';

class InlineBackgroundWorkDatasource implements BackgroundWorkDatasource {
  const InlineBackgroundWorkDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) => Future(work);
}
