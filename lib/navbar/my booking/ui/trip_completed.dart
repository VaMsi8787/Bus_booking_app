import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import '../../screen/navbar_screen.dart';
import 'ratings_review.dart';

// ─── Cubit ───────────────────────────────────────────────────
abstract class TripCompletedState {}

class TripCompletedInitial extends TripCompletedState {}

class TripCompletedLoaded extends TripCompletedState {}

class TripCompletedCubit extends Cubit<TripCompletedState> {
  TripCompletedCubit() : super(TripCompletedInitial());
  void load() => emit(TripCompletedLoaded());
}

// ─── UI ──────────────────────────────────────────────────────
class TripCompleted extends StatelessWidget {
  const TripCompleted({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TripCompletedCubit()..load(),
      child: const _TripCompletedBody(),
    );
  }
}

class _TripCompletedBody extends StatelessWidget {
  const _TripCompletedBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.greyBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: AppColors.textDark,
            ),
          ),
        ),
        title: const Text('Completed Trip', style: AppTextStyles.appBarTitle),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NavbarScreen(initialIndex: 2),
                ),
              ),
              child: const SupportIconButton(),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking ID:#56477474',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 14),

            // Main ticket card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Keerthan Sai Travels',
                            style: AppTextStyles.heading3,
                          ),
                          Text(
                            'Full AC Semi. Sleeper Travels',
                            style: AppTextStyles.bodySmall,
                          ),
                          SizedBox(height: 6),
                          RatingBadge(rating: 4.2),
                        ],
                      ),
                      const Text(
                        '● Trip Completed',
                        style: TextStyle(
                          color: AppColors.tripCompleted,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const AppDivider(),
                  const SizedBox(height: 12),

                  // Journey
                  const JourneyTimeRow(
                    departureTime: '10:00',
                    arrivalTime: '14:00',
                    duration: '06 Hrs',
                    fromCity: 'Visakhapatnam',
                    toCity: 'Bangalore',
                  ),
                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _InfoCol(
                        label: 'Pickup Date',
                        value: '06 May 2024,10:00',
                      ),
                      _InfoCol(
                        label: 'Departure Date',
                        value: '06 May 2024,14:00',
                        align: CrossAxisAlignment.end,
                      ),
                    ],
                  ),
                  const AppDivider(),
                  const SizedBox(height: 8),

                  const Text(
                    'Bus Passenger Details',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  _PassRow(
                    name: 'Yeswanth',
                    age: '20 Years',
                    gender: 'Male',
                    seat: 'Seat No:03',
                  ),
                  const SizedBox(height: 8),
                  _PassRow(
                    name: 'Lokesh',
                    age: '29 Years',
                    gender: 'Male',
                    seat: 'Seat No:04',
                  ),
                  const AppDivider(),
                  const SizedBox(height: 8),

                  const Text(
                    'Payment Details',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  _PayRow('Basic Billing', '₹344'),
                  _PayRow('GST', '₹24.4'),
                  _PayRow('Other Taxes', '₹12.6'),
                  const AppDivider(),
                  _PayRow('Total Bill Paid Via Gpay', '₹391', isBold: true),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Give Rating card — taps into ratings_review
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RatingsReview()),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Give Rating',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const StarRatingRow(rating: 5, size: 28),
                    const SizedBox(height: 12),
                    Text(
                      'Popular belief. lorem ipsum is not simply random text. it has roots in a piece of classical Popular belief, lorem ipsum is not simply random text. it has roots in a piece of classical Popular belief, lorem ipsum is not simply random text.',
                      style: AppTextStyles.bodySmall.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 70,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        itemBuilder: (_, i) => Container(
                          width: 90,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: AppColors.greyLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.photo,
                            color: AppColors.grey,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: AppColors.white,
        child: AppPrimaryButton(text: 'Download Invoice', onTap: () {}),
      ),
    );
  }
}

class _InfoCol extends StatelessWidget {
  final String label;
  final String value;
  final CrossAxisAlignment align;
  const _InfoCol({
    required this.label,
    required this.value,
    this.align = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _PassRow extends StatelessWidget {
  final String name, age, gender, seat;
  const _PassRow({
    required this.name,
    required this.age,
    required this.gender,
    required this.seat,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                Text(age, style: AppTextStyles.bodySmall),
                const SizedBox(width: 8),
                GenderBadge(gender: gender),
              ],
            ),
          ],
        ),
        Text(seat, style: AppTextStyles.bodySmall),
      ],
    );
  }
}

class _PayRow extends StatelessWidget {
  final String label, value;
  final bool isBold;
  const _PayRow(this.label, this.value, {this.isBold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isBold
                ? AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)
                : AppTextStyles.bodySmall,
          ),
          Text(
            value,
            style: isBold ? AppTextStyles.priceLarge : AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }
}
