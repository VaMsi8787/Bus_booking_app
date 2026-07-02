part of 'search_buses_cubit.dart';

abstract class SearchBusesState {}

class SearchBusesInitial extends SearchBusesState {}

class SearchBusesLoading extends SearchBusesState {}

class SearchBusesLoaded extends SearchBusesState {
  final List<Map<String, dynamic>> buses;
  final String fromLocation;
  final String toLocation;
  SearchBusesLoaded({
    required this.buses,
    required this.fromLocation,
    required this.toLocation,
  });
}

class SearchBusesError extends SearchBusesState {
  final String message;
  SearchBusesError(this.message);
}
