import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../data/auth_repository.dart';
import '../entities/user.dart';

/// Login use case - handles user authentication
class LoginUseCase implements UseCase<User, LoginParams> {
  final AuthRepository repository;

  LoginUseCase(this.repository);

  @override
  void validate(LoginParams params) {}

  @override
  Future<User> call(LoginParams params) async {
    // Validate input parameters
    if (params.email.isEmpty) {
      throw ValidationFailure(message: 'Email cannot be empty');
    }
    if (!params.email.contains('@')) {
      throw ValidationFailure(message: 'Invalid email format');
    }
    if (params.password.isEmpty) {
      throw ValidationFailure(message: 'Password cannot be empty');
    }
    if (params.password.length < 6) {
      throw ValidationFailure(
          message: 'Password must be at least 6 characters');
    }

    // Attempt login
    return await repository.login(
        email: params.email, password: params.password);
  }
}

/// Parameters for login
class LoginParams {
  final String email;
  final String password;

  LoginParams({required this.email, required this.password});
}

/// Register use case - handles new user registration
class RegisterUseCase implements UseCase<User, RegisterParams> {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  @override
  void validate(RegisterParams params) {}

  @override
  Future<User> call(RegisterParams params) async {
    // Validate input parameters
    if (params.email.isEmpty) {
      throw ValidationFailure(message: 'Email cannot be empty');
    }
    if (!params.email.contains('@')) {
      throw ValidationFailure(message: 'Invalid email format');
    }
    if (params.password.isEmpty) {
      throw ValidationFailure(message: 'Password cannot be empty');
    }
    if (params.password.length < 6) {
      throw ValidationFailure(
          message: 'Password must be at least 6 characters');
    }
    if (params.name.isEmpty) {
      throw ValidationFailure(message: 'Name cannot be empty');
    }

    // Attempt registration
    return await repository.register(
      email: params.email,
      password: params.password,
      displayName: params.name,
    );
  }
}

/// Parameters for registration
class RegisterParams {
  final String email;
  final String password;
  final String name;

  RegisterParams({
    required this.email,
    required this.password,
    required this.name,
  });
}

/// Logout use case - handles user logout
class LogoutUseCase implements UseCase<void, void> {
  final AuthRepository repository;

  LogoutUseCase(this.repository);

  @override
  void validate(void params) {}

  @override
  Future<void> call(void params) async {
    return await repository.logout();
  }
}

/// Get current user use case
class GetCurrentUserUseCase implements UseCase<User, void> {
  final AuthRepository repository;

  GetCurrentUserUseCase(this.repository);

  @override
  void validate(void params) {}

  @override
  Future<User> call(void params) async {
    final user = await repository.getCurrentUser();
    if (user == null) {
      throw AuthFailure(message: 'No user logged in');
    }
    return user;
  }
}

/// Check if user is authenticated
class IsAuthenticatedUseCase implements UseCase<bool, void> {
  final AuthRepository repository;

  IsAuthenticatedUseCase(this.repository);

  @override
  void validate(void params) {}

  @override
  Future<bool> call(void params) async {
    return await repository.isAuthenticated();
  }
}

/// Reset password use case
class ResetPasswordUseCase implements UseCase<void, String> {
  final AuthRepository repository;

  ResetPasswordUseCase(this.repository);

  @override
  void validate(String email) {}

  @override
  Future<void> call(String email) async {
    if (email.isEmpty) {
      throw ValidationFailure(message: 'Email cannot be empty');
    }
    if (!email.contains('@')) {
      throw ValidationFailure(message: 'Invalid email format');
    }
    return await repository.resetPassword(email);
  }
}
