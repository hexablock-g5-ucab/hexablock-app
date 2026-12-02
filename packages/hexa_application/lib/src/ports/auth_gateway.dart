import '../use_cases/auth_requests.dart';
import '../use_cases/result.dart';
import '../use_cases/unit.dart';
import 'session.dart';

/// Port to the accounts of the API (FR-015).
abstract interface class IAuthGateway {
  Future<Result<Session, AppFailure>> login(LoginRequest request);

  /// Creates the account. It does not sign the player in.
  Future<Result<Unit, AppFailure>> register(RegisterRequest request);
}
