import 'dart:async';
import 'dart:isolate';

import '../../domain/contracts/background_work_datasource.dart';

class IoBackgroundWorkDatasource implements BackgroundWorkDatasource {
  const IoBackgroundWorkDatasource();

  @override
  Future<T> run<T>(FutureOr<T> Function() work) => Isolate.run(work);
}
