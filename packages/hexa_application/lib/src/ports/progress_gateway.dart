import '../use_cases/result.dart';
import 'progress.dart';

/// Port to the progress kept by the API (FR-016).
abstract interface class IProgressGateway {
  /// Sends [p] and returns the progress the server merged it into.
  Future<Result<Progress, AppFailure>> sync(Progress p);
}
