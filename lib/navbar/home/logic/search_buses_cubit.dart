import 'package:flutter_bloc/flutter_bloc.dart';

part 'search_buses_state.dart';

class SearchBusesCubit extends Cubit<SearchBusesState> {
  SearchBusesCubit() : super(SearchBusesInitial());

  List<Map<String, dynamic>> _allBuses = [];

  void searchBuses(String from, String to, String date) {
    emit(SearchBusesLoading());
    Future.delayed(const Duration(milliseconds: 700), () {
      _allBuses = [
        {
          'id': 'BUS001',
          'name': 'Shamoli Travels',
          'type': 'AC Sleeper',
          'rating': 4.2,
          'departureTime': '10:00',
          'arrivalTime': '14:00',
          'duration': '06 Hrs',
          'price': '₹167',
          'totalSeats': 30,
          'sleeperSeats': 12,
          'semiSleeperSeats': 8,
          'hasWifi': true,
          'hasCharging': true,
        },
        {
          'id': 'BUS002',
          'name': 'Vikram Travels',
          'type': 'Non AC Sleeper',
          'rating': 3.9,
          'departureTime': '11:00',
          'arrivalTime': '15:00',
          'duration': '06 Hrs',
          'price': '₹150',
          'totalSeats': 30,
          'sleeperSeats': 12,
          'semiSleeperSeats': 8,
          'hasWifi': false,
          'hasCharging': true,
        },
        {
          'id': 'BUS003',
          'name': 'Big Bus Travels',
          'type': 'AC Seater',
          'rating': 4.5,
          'departureTime': '12:00',
          'arrivalTime': '16:00',
          'duration': '06 Hrs',
          'price': '₹200',
          'totalSeats': 40,
          'sleeperSeats': 0,
          'semiSleeperSeats': 0,
          'hasWifi': true,
          'hasCharging': true,
        },
        {
          'id': 'BUS004',
          'name': 'SKS Travels',
          'type': 'Non AC Semi Sleeper',
          'rating': 4.0,
          'departureTime': '13:00',
          'arrivalTime': '17:00',
          'duration': '06 Hrs',
          'price': '₹120',
          'totalSeats': 35,
          'sleeperSeats': 0,
          'semiSleeperSeats': 35,
          'hasWifi': false,
          'hasCharging': false,
        },
        {
          'id': 'BUS005',
          'name': 'Keerthan Sai Travels',
          'type': 'AC Semi Sleeper',
          'rating': 4.8,
          'departureTime': '14:00',
          'arrivalTime': '18:00',
          'duration': '06 Hrs',
          'price': '₹250',
          'totalSeats': 30,
          'sleeperSeats': 0,
          'semiSleeperSeats': 30,
          'hasWifi': true,
          'hasCharging': true,
        },
      ];
      emit(
        SearchBusesLoaded(fromLocation: from, toLocation: to, buses: _allBuses),
      );
    });
  }

  void filterBuses(List<String> selectedTypes) {
    if (state is SearchBusesLoaded) {
      final currentState = state as SearchBusesLoaded;
      if (selectedTypes.isEmpty) {
        emit(
          SearchBusesLoaded(
            fromLocation: currentState.fromLocation,
            toLocation: currentState.toLocation,
            buses: _allBuses,
          ),
        );
        return;
      }
      final filtered = _allBuses.where((bus) {
        final type = bus['type'] as String;
        return selectedTypes.any((t) => type.contains(t));
      }).toList();
      emit(
        SearchBusesLoaded(
          fromLocation: currentState.fromLocation,
          toLocation: currentState.toLocation,
          buses: filtered,
        ),
      );
    }
  }
}
