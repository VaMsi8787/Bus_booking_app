import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import '../../screen/navbar_screen.dart';
import 'cancelled_ticket.dart';
import 'trip_completed.dart';

// ─── Cubit ───────────────────────────────────────────────────
abstract class TicketState {}

class TicketInitial extends TicketState {}

class TicketLoaded extends TicketState {
  final Map<String, dynamic> booking;
  TicketLoaded(this.booking);
}

class TicketCancelRequested extends TicketState {
  final Map<String, dynamic> booking;
  TicketCancelRequested(this.booking);
}

class TicketCancelConfirmed extends TicketState {}

class TicketCubit extends Cubit<TicketState> {
  TicketCubit() : super(TicketInitial());

  void loadTicket(Map<String, dynamic> booking) => emit(TicketLoaded(booking));

  void requestCancel(Map<String, dynamic> booking) =>
      emit(TicketCancelRequested(booking));

  void confirmCancel() => emit(TicketCancelConfirmed());

  void keepSearching(Map<String, dynamic> booking) =>
      emit(TicketLoaded(booking));
}

// ─── UI ──────────────────────────────────────────────────────
class TicketViewConfirmation extends StatelessWidget {
  final Map<String, dynamic> booking;
  const TicketViewConfirmation({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TicketCubit()..loadTicket(booking),
      child: const _TicketViewBody(),
    );
  }
}

class _TicketViewBody extends StatelessWidget {
  const _TicketViewBody();

  // ── Cancellation Policy bottom sheet ─────────────────────
  void _showCancellationPolicySheet(
    BuildContext context,
    Map<String, dynamic> booking,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return BlocProvider.value(
          value: context.read<TicketCubit>(),
          child: _CancellationPolicySheet(booking: booking),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TicketCubit, TicketState>(
      listener: (context, state) {
        if (state is TicketCancelConfirmed) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const CancelledTicket()),
          );
        }
      },
      builder: (context, state) {
        if (state is TicketInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final booking = state is TicketLoaded
            ? state.booking
            : state is TicketCancelRequested
            ? state.booking
            : <String, dynamic>{};

        final isCompleted = booking['status'] == 'completed';
        final isCancelled = booking['status'] == 'cancelled';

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
            title: const Text(
              'Ticket Details',
              style: AppTextStyles.appBarTitle,
            ),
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
                      // Operator + status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text(
                                'Shamoli Travels',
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
                          if (isCompleted)
                            const Text(
                              '● Trip Completed',
                              style: TextStyle(
                                color: AppColors.tripCompleted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          if (!isCompleted && !isCancelled)
                            const Text(
                              '● Trip Confirmed',
                              style: TextStyle(
                                color: AppColors.tripConfirmed,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const AppDivider(),
                      const SizedBox(height: 12),

                      const JourneyTimeRow(
                        departureTime: '10:00',
                        arrivalTime: '14:00',
                        duration: '06 Hrs',
                        fromCity: 'Visakhapatnam',
                        toCity: 'Bangalore',
                      ),
                      const SizedBox(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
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
                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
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
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const _PassengerRow(
                        name: 'Yeswanth',
                        age: '20 Years',
                        gender: 'Male',
                        seat: 'Seat No:03',
                      ),
                      const SizedBox(height: 10),
                      const _PassengerRow(
                        name: 'Lokesh',
                        age: '29 Years',
                        gender: 'Male',
                        seat: 'Seat No:04',
                      ),
                      const AppDivider(),
                      const SizedBox(height: 8),

                      const Text(
                        'Payment Details',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const _PaymentRow('Basic Billing', '₹344'),
                      const _PaymentRow('GST', '₹24.4'),
                      const _PaymentRow('Other Taxes', '₹12.6'),
                      const AppDivider(),
                      _PaymentRow(
                        isCompleted ? 'Total Bill Paid Via Gpay' : 'Total Bill',
                        '₹391',
                        isBold: true,
                      ),

                      if (isCancelled)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            '● Due to Heavy Price',
                            style: TextStyle(
                              color: AppColors.red,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                if (isCompleted) ...[
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TripCompleted()),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Give Rating', style: AppTextStyles.bodyLarge),
                          SizedBox(height: 10),
                          StarRatingRow(rating: 0, size: 28),
                        ],
                      ),
                    ),
                  ),
                ],

                // Cancellation Policy row (tap → bottom sheet)
                if (!isCompleted && !isCancelled) ...[
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _showCancellationPolicySheet(context, booking),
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
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Cancellation Policy',
                            style: AppTextStyles.bodyLarge,
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: AppColors.grey,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 100),
              ],
            ),
          ),

          bottomNavigationBar: !isCompleted && !isCancelled
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: AppColors.white,
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          // Cancel Ticket → shows cancellation policy bottom sheet
                          onPressed: () =>
                              _showCancellationPolicySheet(context, booking),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            side: const BorderSide(color: AppColors.divider),
                          ),
                          child: const Text(
                            'Cancel Ticket',
                            style: TextStyle(color: AppColors.textGrey),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppPrimaryButton(
                          text: 'Download Invoice',
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                )
              : Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  color: AppColors.white,
                  child: AppPrimaryButton(
                    text: 'Download Invoice',
                    onTap: () {},
                  ),
                ),
        );
      },
    );
  }
}

// ── Cancellation Policy Bottom Sheet ─────────────────────────
class _CancellationPolicySheet extends StatelessWidget {
  final Map<String, dynamic> booking;
  const _CancellationPolicySheet({required this.booking});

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
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Text('Cancellation Policy', style: AppTextStyles.heading2),
          const SizedBox(height: 16),
          const AppDivider(),
          const SizedBox(height: 12),

          // Header row
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Time of Cancellation',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Text(
                'Approx Refund',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Policy rows
          _PolicyRow(
            desc: 'Free Cancellation Before 05 May\n2023 11:45PM',
            refund: '100% Refund',
            isCurrentSlab: false,
            isGreyed: true,
          ),
          _PolicyRow(
            desc: 'Between 05 May 2024 to 06 May\n2024 11:45PM',
            refund: '75% Refund',
            isCurrentSlab: false,
            isGreyed: true,
          ),
          _PolicyRow(
            desc: 'Between 06 May 2024 to 06 May\n2024 11:45PM',
            refund: '35% Refund',
            isCurrentSlab: true,
            isGreyed: false,
          ),
          _PolicyRow(
            desc: 'No Refundable amount after 07\nMay 2024 09:00AM',
            refund: '0% Refund',
            isCurrentSlab: false,
            isGreyed: false,
          ),

          const SizedBox(height: 24),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  // Cancel Request → close policy sheet, then show cancel request sheet
                  onPressed: () {
                    Navigator.pop(context); // close policy sheet
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: AppColors.white,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      builder: (_) => const _CancelRequestSheet(),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.divider),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Cancel Request',
                    style: TextStyle(color: AppColors.textGrey),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppPrimaryButton(
                  text: 'Keep Searching',
                  // Keep Searching → just dismiss sheet, stay on parent screen
                  onTap: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Cancel Request Bottom Sheet ───────────────────────────────
class _CancelRequestSheet extends StatefulWidget {
  const _CancelRequestSheet();

  @override
  State<_CancelRequestSheet> createState() => _CancelRequestSheetState();
}

class _CancelRequestSheetState extends State<_CancelRequestSheet> {
  String? _selectedReason;

  final List<String> _reasons = [
    'Change in travel plans',
    'Found a better option',
    'Emergency / personal reason',
    'Booked by mistake',
    'Due to heavy price',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            const Text('Cancel Request', style: AppTextStyles.heading2),
            const SizedBox(height: 6),
            const Text(
              'Please select a reason for cancellation',
              style: TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),
            const AppDivider(),
            const SizedBox(height: 12),

            // Reason list
            ..._reasons.map((reason) {
              final isSelected = _selectedReason == reason;
              return GestureDetector(
                onTap: () => setState(() => _selectedReason = reason),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryDark.withValues(alpha: 0.06)
                        : AppColors.greyBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryDark
                          : Colors.transparent,
                      width: 1.4,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primaryDark
                                : AppColors.grey,
                            width: 2,
                          ),
                          color: isSelected
                              ? AppColors.primaryDark
                              : Colors.transparent,
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check,
                                size: 12,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          reason,
                          style: TextStyle(
                            fontSize: 14,
                            color: isSelected
                                ? AppColors.primaryDark
                                : AppColors.textDark,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    // No Wait → dismiss sheet, stay on parent (ticket view) screen
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.divider),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'No Wait',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Opacity(
                    opacity: _selectedReason == null ? 0.5 : 1.0,
                    child: AppPrimaryButton(
                      text: 'Yes Cancel',
                      // Only navigate when a reason is selected
                      onTap: _selectedReason == null
                          ? () {}
                          : () {
                              Navigator.pop(
                                context,
                              ); // close cancel request sheet
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CancelledTicket(),
                                ),
                              );
                            },
                    ),
                  ),
                ),
              ],
            ),

            if (_selectedReason == null)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Center(
                  child: Text(
                    'Please select a reason to proceed',
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PolicyRow extends StatelessWidget {
  final String desc;
  final String refund;
  final bool isCurrentSlab;
  final bool isGreyed;

  const _PolicyRow({
    required this.desc,
    required this.refund,
    required this.isCurrentSlab,
    required this.isGreyed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: desc,
                    style: TextStyle(
                      fontSize: 13,
                      color: isGreyed ? AppColors.textGrey : AppColors.textDark,
                    ),
                  ),
                  if (isCurrentSlab)
                    const TextSpan(
                      text: '  ● Current Slab',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.tripConfirmed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            refund,
            style: TextStyle(
              fontSize: 13,
              color: isGreyed ? AppColors.textGrey : AppColors.textDark,
              fontWeight: isCurrentSlab ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers ─────────────────────────────────────────────────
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

class _PaymentRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  const _PaymentRow(this.label, this.value, {this.isBold = false});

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
