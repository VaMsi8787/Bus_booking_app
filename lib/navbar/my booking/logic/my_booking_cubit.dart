import 'package:flutter_bloc/flutter_bloc.dart';

part 'my_booking_state.dart';

class MyBookingCubit extends Cubit<MyBookingState> {
  MyBookingCubit() : super(MyBookingInitial());

  void loadBookings(String filter) {
    emit(MyBookingLoading());
    Future.delayed(const Duration(milliseconds: 500), () {
      emit(
        MyBookingLoaded(
          filter: filter,
          bookings:
              [
                {
                  'id': 'BK001',
                  'date': 'Jt.Date:12th May 2024,10:00AM',
                  'departureTime': '10:00',
                  'arrivalTime': '14:00',
                  'fromCity': 'Visakhapatnam',
                  'toCity': 'Bangalore',
                  'operator': 'Shamoli Travels',
                  'status': 'upcoming',
                  'cancelReason': null,
                  'hasRating': false,
                },
                {
                  'id': 'BK002',
                  'date': 'Jt.Date:12th May 2024,10:00AM',
                  'departureTime': '10:00',
                  'arrivalTime': '14:00',
                  'fromCity': 'Visakhapatnam',
                  'toCity': 'Bangalore',
                  'operator': 'Vikram Travels',
                  'status': 'upcoming',
                  'cancelReason': null,
                  'hasRating': false,
                },
                {
                  'id': 'BK003',
                  'date': 'Jt.Date:12th May 2024,10:00AM',
                  'departureTime': '10:00',
                  'arrivalTime': '14:00',
                  'fromCity': 'Visakhapatnam',
                  'toCity': 'Bangalore',
                  'operator': 'Big Bus Travels',
                  'status': 'cancelled',
                  'cancelReason': 'Due to Heavy Price',
                  'hasRating': false,
                },
                {
                  'id': 'BK004',
                  'date': 'Jt.Date:12th May 2024,10:00AM',
                  'departureTime': '10:00',
                  'arrivalTime': '14:00',
                  'fromCity': 'Visakhapatnam',
                  'toCity': 'Bangalore',
                  'operator': 'Keerthan Sai Travels',
                  'status': 'completed',
                  'cancelReason': null,
                  'hasRating': true,
                },
              ].where((b) {
                if (filter == 'All') return true;
                if (filter == 'Upcoming') return b['status'] == 'upcoming';
                if (filter == 'Completed') return b['status'] == 'completed';
                if (filter == 'Cancelled') return b['status'] == 'cancelled';
                return true;
              }).toList(),
        ),
      );
    });
  }
}
