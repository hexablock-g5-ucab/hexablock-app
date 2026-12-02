import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../mothers/dio_exception_mother.dart';

/// Scenarios for turning an HTTP-client error into a failure kind.
class ProblemJsonMapperTestApi {
  DioException? _error;
  AppFailure? _failure;

  ProblemJsonMapperTestApi givenTheServerAnsweredWithAProblem(int status) =>
      _given(DioExceptionMother.problem(status));

  ProblemJsonMapperTestApi givenTheServerAnsweredWithAPage(int status) =>
      _given(DioExceptionMother.page(status));

  ProblemJsonMapperTestApi givenTheServerAnsweredWithoutABody(int status) =>
      _given(DioExceptionMother.withoutBody(status));

  ProblemJsonMapperTestApi givenAProblemWhoseBodyClaimsAnotherStatus({
    required int httpStatus,
    required int bodyStatus,
  }) => _given(
    DioExceptionMother.problemClaiming(
      httpStatus: httpStatus,
      bodyStatus: bodyStatus,
    ),
  );

  ProblemJsonMapperTestApi givenTheConnectionTimedOut() =>
      _given(DioExceptionMother.transport(DioExceptionType.connectionTimeout));

  ProblemJsonMapperTestApi givenSendingTimedOut() =>
      _given(DioExceptionMother.transport(DioExceptionType.sendTimeout));

  ProblemJsonMapperTestApi givenReceivingTimedOut() =>
      _given(DioExceptionMother.transport(DioExceptionType.receiveTimeout));

  ProblemJsonMapperTestApi givenThereWasNoConnection() =>
      _given(DioExceptionMother.transport(DioExceptionType.connectionError));

  ProblemJsonMapperTestApi givenTheCertificateWasRejected() =>
      _given(DioExceptionMother.transport(DioExceptionType.badCertificate));

  ProblemJsonMapperTestApi givenTheRequestWasCancelled() =>
      _given(DioExceptionMother.transport(DioExceptionType.cancel));

  ProblemJsonMapperTestApi givenAnUnknownTransportError() =>
      _given(DioExceptionMother.transport(DioExceptionType.unknown));

  ProblemJsonMapperTestApi whenTheErrorIsMapped() {
    _failure = const ProblemJsonMapper().toFailure(_error!);
    return this;
  }

  ProblemJsonMapperTestApi thenTheFailureIs(FailureKind kind) {
    expect(_failure?.kind, kind);
    return this;
  }

  ProblemJsonMapperTestApi _given(DioException error) {
    _error = error;
    return this;
  }
}
