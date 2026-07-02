part of 'home_cubit.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final String userName;
  final List<Map<String, dynamic>> suggestedDestinations;
  final List<Map<String, dynamic>> offers;
  HomeLoaded({
    required this.userName,
    required this.suggestedDestinations,
    required this.offers,
  });
}

class HomeError extends HomeState {
  final String message;
  HomeError(this.message);
}

class BusSearchTriggered extends HomeState {
  final String fromLocation;
  final String toLocation;
  final String date;
  BusSearchTriggered({
    required this.fromLocation,
    required this.toLocation,
    required this.date,
  });
}
