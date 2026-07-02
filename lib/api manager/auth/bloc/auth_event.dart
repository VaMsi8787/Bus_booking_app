part of 'auth_bloc.dart';

abstract class AuthEvent {}

class SendOtpEvent extends AuthEvent {
  final String phoneNumber;
  SendOtpEvent(this.phoneNumber);
}

class VerifyOtpEvent extends AuthEvent {
  final String otp;
  VerifyOtpEvent(this.otp);
}

class ResendOtpEvent extends AuthEvent {
  final String phoneNumber;
  ResendOtpEvent(this.phoneNumber);
}

class CreateAccountEvent extends AuthEvent {
  final String name;
  final String mobile;
  final String email;
  final String gender;
  CreateAccountEvent({
    required this.name,
    required this.mobile,
    required this.email,
    required this.gender,
  });
}

class LogoutEvent extends AuthEvent {}
