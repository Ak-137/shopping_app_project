import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;

  AuthBloc(this._authService) : super(AuthInitialState()) {
    on<AuthCheckStatusEvent>(_onCheckStatus);
    on<AuthLoginEvent>(_onLogin);
    on<AuthRegisterEvent>(_onRegister);
    on<AuthLogoutEvent>(_onLogout);
    on<AuthUpdateProfileEvent>(_onUpdateProfile);
    on<AuthChangePasswordEvent>(_onChangePassword);
  }

  Future<void> _onCheckStatus(
    AuthCheckStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());

    try {
      if (_authService.isLoggedIn && _authService.currentUser != null) {
        emit(AuthAuthenticatedState(user: _authService.currentUser!));
      } else {
        emit(AuthUnauthenticatedState());
      }
    } catch (e) {
      emit(AuthErrorState(message: 'Failed to check authentication status'));
    }
  }

  Future<void> _onLogin(AuthLoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState());

    try {
      final result = await _authService.login(
        usernameOrEmail: event.usernameOrEmail,
        password: event.password,
      );

      if (result.isSuccess && result.user != null) {
        emit(AuthAuthenticatedState(user: result.user!));
      } else {
        emit(AuthErrorState(message: result.errorMessage ?? 'Login failed'));
      }
    } catch (e) {
      emit(AuthErrorState(message: 'Login failed: ${e.toString()}'));
    }
  }

  Future<void> _onRegister(
    AuthRegisterEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoadingState());

    try {
      final result = await _authService.register(
        username: event.username,
        email: event.email,
        password: event.password,
        firstName: event.firstName,
        lastName: event.lastName,
        phone: event.phone,
      );

      if (result.isSuccess && result.user != null) {
        emit(AuthAuthenticatedState(user: result.user!));
      } else {
        emit(
          AuthErrorState(message: result.errorMessage ?? 'Registration failed'),
        );
      }
    } catch (e) {
      emit(AuthErrorState(message: 'Registration failed: ${e.toString()}'));
    }
  }

  Future<void> _onLogout(AuthLogoutEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState());

    try {
      await _authService.logout();
      emit(AuthUnauthenticatedState());
    } catch (e) {
      emit(AuthErrorState(message: 'Logout failed: ${e.toString()}'));
    }
  }

  Future<void> _onUpdateProfile(
    AuthUpdateProfileEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (state is! AuthAuthenticatedState) {
      emit(AuthErrorState(message: 'User not authenticated'));
      return;
    }

    emit(AuthLoadingState());

    try {
      final result = await _authService.updateProfile(
        firstName: event.firstName,
        lastName: event.lastName,
        phone: event.phone,
        profileImage: event.profileImage,
      );

      if (result.isSuccess && result.user != null) {
        emit(AuthAuthenticatedState(user: result.user!));
      } else {
        emit(
          AuthErrorState(
            message: result.errorMessage ?? 'Profile update failed',
          ),
        );
      }
    } catch (e) {
      emit(AuthErrorState(message: 'Profile update failed: ${e.toString()}'));
    }
  }

  Future<void> _onChangePassword(
    AuthChangePasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (state is! AuthAuthenticatedState) {
      emit(AuthErrorState(message: 'User not authenticated'));
      return;
    }

    final currentUser = (state as AuthAuthenticatedState).user;
    emit(AuthLoadingState());

    try {
      final result = await _authService.changePassword(
        currentPassword: event.currentPassword,
        newPassword: event.newPassword,
      );

      if (result.isSuccess) {
        emit(AuthAuthenticatedState(user: currentUser));
      } else {
        emit(
          AuthErrorState(
            message: result.errorMessage ?? 'Password change failed',
          ),
        );
      }
    } catch (e) {
      emit(AuthErrorState(message: 'Password change failed: ${e.toString()}'));
    }
  }
}
