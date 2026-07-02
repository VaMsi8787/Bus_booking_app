import 'package:flutter_bloc/flutter_bloc.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  void loadHome() {
    emit(HomeLoading());
    Future.delayed(const Duration(milliseconds: 600), () {
      emit(
        HomeLoaded(
          userName: 'Yeswanth',
          suggestedDestinations: [
            {'city': 'Kakinada', 'price': '₹167', 'buses': '1290+ Buses'},
            {'city': 'Srikakulam', 'price': '₹210', 'buses': '12+ Buses'},
            {'city': 'Rajmundry', 'price': '₹360', 'buses': '90+ Buses'},
            {'city': 'Odisha', 'price': '₹450', 'buses': '30+ Buses'},
          ],
          offers: [
            {'title': 'Best In Offer Zone', 'subtitle': 'Get flat 75% Offer'},
            {'title': 'Best In Offer Zone', 'subtitle': 'Get flat 75% Offer'},
          ],
        ),
      );
    });
  }

  void searchBuses({
    required String fromLocation,
    required String toLocation,
    required String date,
  }) {
    emit(
      BusSearchTriggered(
        fromLocation: fromLocation,
        toLocation: toLocation,
        date: date,
      ),
    );
  }
}
