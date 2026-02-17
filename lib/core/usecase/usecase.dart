/// Base use case interface for the Clean Architecture domain layer
/// Follows the contract pattern for business logic operations
abstract class UseCase<Type, Params> {
  /// Executes the use case with given parameters
  /// Returns a Future containing either a success result or a Failure
  Future<Type> call(Params params);

  /// Validates parameters before execution
  /// Throws ValidationFailure if params are invalid
  void validate(Params params) {}
}

/// Parameterless use case for operations that don't require input
abstract class UseCaseNoParams<Type> {
  Future<Type> call();
}

/// Common marker class for use case parameters
class NoParams {
  const NoParams();

  factory NoParams.instance() => const NoParams();
}

/// Wrapper for Either pattern results
/// L represents Failure/Left, R represents Success/Right
sealed class Either<L, R> {
  const Either();

  bool get isLeft => this is _Left<L, R>;
  bool get isRight => this is _Right<L, R>;

  L? get leftValue {
    final self = this;
    if (self is _Left<L, R>) return self.value;
    return null;
  }

  R? get rightValue {
    final self = this;
    if (self is _Right<L, R>) return self.value;
    return null;
  }

  /// Maps the Right value to a new type
  Either<L, NewR> mapRight<NewR>(NewR Function(R) f) {
    final self = this;
    if (self is _Left<L, R>) return _Left(self.value);
    if (self is _Right<L, R>) return _Right(f(self.value));
    throw StateError('Unexpected Either subtype');
  }

  /// Maps the Left value to a new type
  Either<NewL, R> mapLeft<NewL>(NewL Function(L) f) {
    final self = this;
    if (self is _Left<L, R>) return _Left(f(self.value));
    if (self is _Right<L, R>) return _Right(self.value);
    throw StateError('Unexpected Either subtype');
  }

  /// Folds both sides into a single value
  T fold<T>(T Function(L) leftFn, T Function(R) rightFn) {
    final self = this;
    if (self is _Left<L, R>) return leftFn(self.value);
    if (self is _Right<L, R>) return rightFn(self.value);
    throw StateError('Unexpected Either subtype');
  }
}

class _Left<L, R> extends Either<L, R> {
  final L value;
  const _Left(this.value);
}

class _Right<L, R> extends Either<L, R> {
  final R value;
  const _Right(this.value);
}

/// Helper constructors for Either
class Left<L, R> extends _Left<L, R> {
  const Left(super.value) : super();
}

class Right<L, R> extends _Right<L, R> {
  const Right(super.value) : super();
}

/// Result type alias for common use case returns
typedef Result<F, T> = Either<F, T>;
