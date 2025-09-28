import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import '../../data/models/user_model.dart';
import '../../data/models/role_enum.dart';
import '../../data/repositories/auth_repository.dart';
import '../common/widgets/validation/email.dart';
import '../common/widgets/validation/password.dart';

// Auth State
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final UserModel user;
  final String accessToken;

  const AuthAuthenticated({
    required this.user,
    required this.accessToken,
  });

  @override
  List<Object?> get props => [user, accessToken];

  @override
  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'accessToken': accessToken,
    };
  }

  factory AuthAuthenticated.fromJson(Map<String, dynamic> json) {
    return AuthAuthenticated(
      user: UserModel.fromJson(json['user']),
      accessToken: json['accessToken'],
    );
  }
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

// Login State
abstract class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object?> get props => [];
}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {}

class LoginError extends LoginState {
  final String message;

  const LoginError(this.message);

  @override
  List<Object?> get props => [message];
}

// Register State
abstract class RegisterState extends Equatable {
  const RegisterState();

  @override
  List<Object?> get props => [];
}

class RegisterInitial extends RegisterState {}

class RegisterLoading extends RegisterState {}

class RegisterSuccess extends RegisterState {}

class RegisterError extends RegisterState {
  final String message;

  const RegisterError(this.message);

  @override
  List<Object?> get props => [message];
}

// Forgot Password State
abstract class ForgotPasswordState extends Equatable {
  const ForgotPasswordState();

  @override
  List<Object?> get props => [];
}

class ForgotPasswordInitial extends ForgotPasswordState {}

class ForgotPasswordLoading extends ForgotPasswordState {}

class ForgotPasswordSuccess extends ForgotPasswordState {}

class ForgotPasswordError extends ForgotPasswordState {
  final String message;

  const ForgotPasswordError(this.message);

  @override
  List<Object?> get props => [message];
}

// Auth Cubit
class AuthCubit extends HydratedCubit<AuthState> {
  final AuthRepository _authRepository = AuthRepository();

  AuthCubit() : super(AuthInitial());

  // Initialize auth state on app start
  Future<void> initialize() async {
    final isLoggedIn = await _authRepository.isLoggedIn();
    if (isLoggedIn) {
      try {
        final user = await _authRepository.getCurrentUser();
        final token = await _authRepository.getAccessToken();
        if (token != null) {
          emit(AuthAuthenticated(user: user, accessToken: token));
        } else {
          emit(AuthUnauthenticated());
        }
      } catch (e) {
        // If we can't get user data, logout
        await logout();
      }
    } else {
      emit(AuthUnauthenticated());
    }
  }

  // Login
  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final authUser = await _authRepository.login(
        email: email,
        password: password,
      );
      
      emit(AuthAuthenticated(
        user: authUser.user,
        accessToken: authUser.accessToken,
      ));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // Register
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    emit(AuthLoading());
    try {
      final authUser = await _authRepository.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );
      
      emit(AuthAuthenticated(
        user: authUser.user,
        accessToken: authUser.accessToken,
      ));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // Forgot Password
  Future<void> forgotPassword({required String email}) async {
    emit(AuthLoading());
    try {
      await _authRepository.forgotPassword(email: email);
      // For forgot password, we don't change auth state, just show success
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _authRepository.logout();
      emit(AuthUnauthenticated());
    } catch (e) {
      // Even if logout fails, we should still emit unauthenticated
      emit(AuthUnauthenticated());
    }
  }

  // Check if user is admin
  bool isAdmin() {
    final state = this.state;
    if (state is AuthAuthenticated) {
      return state.user.role == Role.admin;
    }
    return false;
  }

  // Get current user
  UserModel? getCurrentUser() {
    final state = this.state;
    if (state is AuthAuthenticated) {
      return state.user;
    }
    return null;
  }

  @override
  AuthState? fromJson(Map<String, dynamic> json) {
    try {
      return AuthAuthenticated.fromJson(json);
    } catch (e) {
      return AuthUnauthenticated();
    }
  }

  Map<String, dynamic>? toJson(AuthState state) {
    if (state is AuthAuthenticated) {
      return state.toJson();
    }
    return null;
  }
}

// Login Cubit
class LoginCubit extends Cubit<LoginState> {
  final AuthCubit _authCubit;
  final AuthRepository _authRepository = AuthRepository();

  LoginCubit(this._authCubit) : super(LoginInitial());

  // Form validation state
  Email email = const Email.pure();
  Password password = const Password.pure();
  bool isValid = false;

  void emailChanged(String value) {
    email = Email.dirty(value);
    password = Password.dirty(password.value);
    _validateForm();
    emit(LoginInitial());
  }

  void passwordChanged(String value) {
    password = Password.dirty(value);
    _validateForm();
    emit(LoginInitial());
  }

  void _validateForm() {
    isValid = email.isValid && password.isValid;
  }

  Future<void> login() async {
    if (!isValid) {
      emit(const LoginError('Please fill in all fields correctly'));
      return;
    }

    emit(LoginLoading());
    
    try {
      await _authCubit.login(
        email: email.value,
        password: password.value,
      );
      emit(LoginSuccess());
    } catch (e) {
      emit(LoginError(e.toString()));
    }
  }
}

// Register Cubit
class RegisterCubit extends Cubit<RegisterState> {
  final AuthCubit _authCubit;
  final AuthRepository _authRepository = AuthRepository();

  RegisterCubit(this._authCubit) : super(RegisterInitial());

  // Form validation state
  String name = '';
  Email email = const Email.pure();
  Password password = const Password.pure();
  ConfirmPassword confirmPassword = const ConfirmPassword.pure();
  String selectedRole = 'user';
  bool isValid = false;

  void nameChanged(String value) {
    name = value;
    _validateForm();
    emit(RegisterInitial());
  }

  void emailChanged(String value) {
    email = Email.dirty(value);
    _validateForm();
    emit(RegisterInitial());
  }

  void passwordChanged(String value) {
    password = Password.dirty(value);
    confirmPassword = ConfirmPassword.dirty(password: password.value, value: confirmPassword.value);
    _validateForm();
    emit(RegisterInitial());
  }

  void confirmPasswordChanged(String value) {
    confirmPassword = ConfirmPassword.dirty(password: password.value, value: value);
    _validateForm();
    emit(RegisterInitial());
  }

  void roleChanged(String role) {
    selectedRole = role;
    emit(RegisterInitial());
  }

  void _validateForm() {
    isValid = name.isNotEmpty && 
              email.isValid && 
              password.isValid && 
              confirmPassword.isValid;
  }

  Future<void> register() async {
    if (!isValid) {
      emit(const RegisterError('Please fill in all fields correctly'));
      return;
    }

    emit(RegisterLoading());
    
    try {
      await _authCubit.register(
        name: name,
        email: email.value,
        password: password.value,
        role: selectedRole,
      );
      emit(RegisterSuccess());
    } catch (e) {
      emit(RegisterError(e.toString()));
    }
  }
}

// Forgot Password Cubit
class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  final AuthCubit _authCubit;
  final AuthRepository _authRepository = AuthRepository();

  ForgotPasswordCubit(this._authCubit) : super(ForgotPasswordInitial());

  // Form validation state
  Email email = const Email.pure();
  bool isValid = false;

  void emailChanged(String value) {
    email = Email.dirty(value);
    _validateForm();
    emit(ForgotPasswordInitial());
  }

  void _validateForm() {
    isValid = email.isValid;
  }

  Future<void> sendResetEmail() async {
    if (!isValid) {
      emit(const ForgotPasswordError('Please enter a valid email address'));
      return;
    }

    emit(ForgotPasswordLoading());
    
    try {
      await _authCubit.forgotPassword(email: email.value);
      emit(ForgotPasswordSuccess());
    } catch (e) {
      emit(ForgotPasswordError(e.toString()));
    }
  }
}
