import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import '../../screen/navbar_screen.dart';

// ─── Cubit ───────────────────────────────────────────────────
abstract class CancelledTicketState {}

class CancelledTicketInitial extends CancelledTicketState {}

class CancelledTicketLoaded extends CancelledTicketState {}

class CancelledTicketCubit extends Cubit<CancelledTicketState> {
  CancelledTicketCubit() : super(CancelledTicketInitial());

  void load() {
    Future.delayed(const Duration(milliseconds: 300), () {
      emit(CancelledTicketLoaded());
    });
  }
}

// ─── UI ──────────────────────────────────────────────────────
class CancelledTicket extends StatelessWidget {
  const CancelledTicket({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CancelledTicketCubit()..load(),
      child: const _CancelledTicketBody(),
    );
  }
}

class _CancelledTicketBody extends StatelessWidget {
  const _CancelledTicketBody();

  void _showCancellationPolicySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _CancellationPolicySheet(),
    );
  }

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
        title: const Text('Cancelled Ticket', style: AppTextStyles.appBarTitle),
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

            // Cancelled ticket card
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
                  // Header row with cancelled stamp
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Big Bus Travels',
                            style: AppTextStyles.heading3,
                          ),
                          Text(
                            'Full AC Semi, Sleeper Travels',
                            style: AppTextStyles.bodySmall,
                          ),
                          SizedBox(height: 6),
                          RatingBadge(rating: 4.2),
                        ],
                      ),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.red, width: 3),
                        ),
                        child: const Center(
                          child: Text(
                            'CANCEL\nLED',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.red,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const AppDivider(),
                  const SizedBox(height: 12),

                  // Journey time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            '10:00',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('Visakhapatnam', style: AppTextStyles.bodySmall),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(
                            Icons.circle,
                            color: AppColors.green,
                            size: 8,
                          ),
                          Container(
                            width: 80,
                            height: 1,
                            color: AppColors.divider,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                          ),
                          const Text(
                            '06 Hrs',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textGrey,
                            ),
                          ),
                          Container(
                            width: 80,
                            height: 1,
                            color: AppColors.divider,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                          ),
                          const Icon(Icons.circle, color: Colors.blue, size: 8),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: const [
                          Text(
                            '14:00',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('Bangalore', style: AppTextStyles.bodySmall),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _InfoBlock(
                        label: 'Pickup Date',
                        value: '06 May 2024,10:00',
                      ),
                      _InfoBlock(
                        label: 'Departure Date',
                        value: '06 May 2024,14:00',
                        align: CrossAxisAlignment.end,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _InfoBlock(
                        label: 'Boarding Point',
                        value: 'Visakhapatnam',
                      ),
                      _InfoBlock(
                        label: 'Dropping Point',
                        value: 'Madhurawada',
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
                  _PassengerRow(
                    name: 'Yeswanth',
                    age: '20 Years',
                    gender: 'Male',
                    seat: 'Seat No:03',
                  ),
                  const SizedBox(height: 10),
                  _PassengerRow(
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
                  _PayRow('Total Bill', '₹391', isBold: true),
                  const SizedBox(height: 8),
                  const Text(
                    '● Due to Heavy Price',
                    style: TextStyle(color: AppColors.red, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Refund status card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order ID :#788985',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Total Refund Amount of ₹391',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'You have cancelled the Ticket',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  _RefundStep(
                    label: 'Booking Cancelled',
                    date: '12 May 2024 at 11:30 AM',
                    isDone: true,
                    isLast: false,
                  ),
                  _RefundStep(
                    label: 'Refund Processed',
                    date: '12 May 2024 at 03:30 PM',
                    isDone: true,
                    isLast: false,
                  ),
                  _RefundStep(
                    label: 'Refund Completed',
                    date: '12 May 2024 at 03:30 PM',
                    isDone: true,
                    isLast: true,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'The Amount will be Refunded within in the payment for 4-5 Days',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Cancellation Policy
            GestureDetector(
              onTap: () => _showCancellationPolicySheet(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('Cancellation Policy', style: AppTextStyles.bodyLarge),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: AppColors.grey,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _CancellationPolicySheet extends StatelessWidget {
  const _CancellationPolicySheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Text('Cancellation Policy', style: AppTextStyles.heading2),
          const SizedBox(height: 6),
          const Text(
            'Your ticket has already been cancelled. Refund timing depends on the original payment method and bank processing.',
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 13,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          const AppDivider(),
          const SizedBox(height: 14),
          const _PolicyRow(
            title: 'Cancelled before 24 hours',
            description: 'Eligible for up to 90% refund after service charges.',
          ),
          const _PolicyRow(
            title: 'Cancelled within 12-24 hours',
            description:
                'Eligible for up to 70% refund after operator charges.',
          ),
          const _PolicyRow(
            title: 'Cancelled within 6-12 hours',
            description:
                'Eligible for up to 50% refund based on bus operator rules.',
          ),
          const _PolicyRow(
            title: 'Cancelled within 6 hours',
            description: 'Refund may not be available for late cancellations.',
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryDark.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 20,
                  color: AppColors.primaryDark,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'For this booking, refund is marked as completed and should reflect in 4-5 business days.',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppPrimaryButton(text: 'OK', onTap: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

class _PolicyRow extends StatelessWidget {
  final String title;
  final String description;

  const _PolicyRow({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: AppTextStyles.bodySmall.copyWith(height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String label;
  final String value;
  final CrossAxisAlignment align;
  const _InfoBlock({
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

class _PassengerRow extends StatelessWidget {
  final String name;
  final String age;
  final String gender;
  final String seat;
  const _PassengerRow({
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
  final String label;
  final String value;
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

class _RefundStep extends StatelessWidget {
  final String label;
  final String date;
  final bool isDone;
  final bool isLast;
  const _RefundStep({
    required this.label,
    required this.date,
    required this.isDone,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isDone ? AppColors.primaryDark : AppColors.grey,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 14),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.divider,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(date, style: AppTextStyles.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
