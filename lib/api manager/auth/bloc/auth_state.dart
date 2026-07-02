part of 'auth_bloc.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class OtpSentSuccess extends AuthState {
  final String phoneNumber;
  OtpSentSuccess(this.phoneNumber);
}

class OtpVerifiedSuccess extends AuthState {
  final bool isNewUser;
  OtpVerifiedSuccess({required this.isNewUser});
}

class AccountCreatedSuccess extends AuthState {}

class AuthFailure extends AuthState {
  final String message;
  AuthFailure(this.message);
}

class LogoutSuccess extends AuthState {}
