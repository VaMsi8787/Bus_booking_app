part of 'my_booking_cubit.dart';

abstract class MyBookingState {}

class MyBookingInitial extends MyBookingState {}

class MyBookingLoading extends MyBookingState {}

class MyBookingLoaded extends MyBookingState {
  final List<Map<String, dynamic>> bookings;
  final String filter;
  MyBookingLoaded({required this.bookings, required this.filter});
}

class MyBookingError extends MyBookingState {
  final String message;
  MyBookingError(this.message);
}
