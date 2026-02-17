/// Base failure class for the application
/// Follows the Either pattern for error handling in functional programming
abstract class Failure {
  final String message;
  final String? code;

  const Failure({required this.message, this.code});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          message == other.message &&
          code == other.code;

  @override
  int get hashCode => Object.hash(message, code);
}

/// Server-related failures
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({required super.message, this.statusCode, super.code});

  factory ServerFailure.fromDioError(dioError) {
    return ServerFailure(
      message: dioError.message ?? 'Server error occurred',
      statusCode: dioError.response?.statusCode,
      code: dioError.response?.statusCode?.toString(),
    );
  }
}

/// Network-related failures
class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'No internet connection',
    super.code = 'NETWORK_ERROR',
  });
}

/// Authentication failures
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code = 'AUTH_ERROR'});

  factory AuthFailure.invalidCredentials() => const AuthFailure(
    message: 'Invalid email or password',
    code: 'INVALID_CREDENTIALS',
  );
  factory AuthFailure.sessionExpired() => const AuthFailure(
    message: 'Session expired. Please login again',
    code: 'SESSION_EXPIRED',
  );
  factory AuthFailure.userNotFound() =>
      const AuthFailure(message: 'User not found', code: 'USER_NOT_FOUND');
}

/// Speech recognition failures
class SpeechFailure extends Failure {
  const SpeechFailure({required super.message, super.code = 'SPEECH_ERROR'});

  factory SpeechFailure.permissionDenied() => const SpeechFailure(
    message: 'Microphone permission required',
    code: 'PERMISSION_DENIED',
  );
  factory SpeechFailure.notAvailable() => const SpeechFailure(
    message: 'Speech recognition not available',
    code: 'NOT_AVAILABLE',
  );
}

/// Analysis failures
class AnalysisFailure extends Failure {
  const AnalysisFailure({
    required super.message,
    super.code = 'ANALYSIS_ERROR',
  });

  factory AnalysisFailure.textTooShort(String minLength) => AnalysisFailure(
    message: 'Text must be at least $minLength characters',
    code: 'TEXT_TOO_SHORT',
  );
  factory AnalysisFailure.recordingTooShort(String minSeconds) =>
      AnalysisFailure(
        message: 'Recording must be at least $minSeconds seconds',
        code: 'RECORDING_TOO_SHORT',
      );
}

/// Validation failures
class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    super.code = 'VALIDATION_ERROR',
  });
}

/// Local storage failures
class StorageFailure extends Failure {
  const StorageFailure({required super.message, super.code = 'STORAGE_ERROR'});
}

/// Unknown/Unexpected failures
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred',
    super.code = 'UNEXPECTED',
  });
}
