import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import '../logic/my_booking_cubit.dart';
import 'ticket_view_confirmation.dart';

class MyBookings extends StatelessWidget {
  const MyBookings({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyBookingCubit()..loadBookings('All'),
      child: const _MyBookingsBody(),
    );
  }
}

class _MyBookingsBody extends StatefulWidget {
  const _MyBookingsBody();

  @override
  State<_MyBookingsBody> createState() => _MyBookingsBodyState();
}

class _MyBookingsBodyState extends State<_MyBookingsBody> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Upcoming', 'Completed', 'Cancelled'];

  void _showFiltersSheet(BuildContext context, {int initialCategory = 0}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FiltersSheet(initialCategory: initialCategory),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: const Text('My Bookings', style: AppTextStyles.heading2),
            ),

            // Filter tabs
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final f = _filters[index];
                  final isSelected = _selectedFilter == f;
                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedFilter = f);
                      context.read<MyBookingCubit>().loadBookings(f);
                    },
                    child: Container(
                      height: 36,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryDark
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryDark
                              : AppColors.divider,
                        ),
                      ),
                      child: Text(
                        f,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textDark,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Booking list
            Expanded(
              child: BlocBuilder<MyBookingCubit, MyBookingState>(
                builder: (context, state) {
                  if (state is MyBookingLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is MyBookingLoaded) {
                    if (state.bookings.isEmpty) {
                      return const Center(
                        child: Text(
                          'No bookings found',
                          style: AppTextStyles.bodyMedium,
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: state.bookings.length,
                      itemBuilder: (context, index) {
                        final booking = state.bookings[index];
                        return _BookingCard(
                          booking: booking,
                          onViewDetails: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TicketViewConfirmation(booking: booking),
                            ),
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 52,
        decoration: const BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            GestureDetector(
              onTap: () => _showFiltersSheet(context),
              child: const _FilterChip(
                icon: Icons.tune,
                label: 'Filters',
                hasArrow: false,
              ),
            ),
            GestureDetector(
              onTap: () => _showFiltersSheet(context, initialCategory: 0),
              child: const _FilterChip(
                icon: Icons.directions_bus_outlined,
                label: 'Bus Type',
                hasArrow: true,
              ),
            ),
            GestureDetector(
              onTap: () => _showFiltersSheet(context, initialCategory: 2),
              child: const _FilterChip(
                icon: Icons.access_time,
                label: 'Arrival Time',
                hasArrow: true,
              ),
            ),
            GestureDetector(
              onTap: () => _showFiltersSheet(context, initialCategory: 1),
              child: const _FilterChip(
                icon: Icons.flight_takeoff,
                label: 'Departure Ti...',
                hasArrow: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final VoidCallback onViewDetails;

  const _BookingCard({required this.booking, required this.onViewDetails});

  @override
  Widget build(BuildContext context) {
    final isCancelled = booking['status'] == 'cancelled';
    final isCompleted = booking['status'] == 'completed';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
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
          // Date header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Text(
              booking['date'],
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            booking['departureTime'],
                            style: AppTextStyles.timeLarge,
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.circle,
                            color: AppColors.green,
                            size: 8,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            ' 06 Hrs ',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textGrey,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.circle, color: Colors.blue, size: 8),
                          const SizedBox(width: 8),
                          Text(
                            booking['arrivalTime'],
                            style: AppTextStyles.timeLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            booking['fromCity'],
                            style: AppTextStyles.bodySmall,
                          ),
                          const SizedBox(width: 40),
                          Text(
                            booking['toCity'],
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(booking['operator'], style: AppTextStyles.bodySmall),

                      if (isCancelled && booking['cancelReason'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '● ${booking['cancelReason']}',
                            style: const TextStyle(
                              color: AppColors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),

                      if (isCompleted && booking['hasRating'])
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Give Rating',
                                style: AppTextStyles.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              const StarRatingRow(rating: 0, size: 22),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    // Bus icon with cancelled stamp overlay
                    Stack(
                      children: [
                        Icon(
                          Icons.directions_bus_outlined,
                          size: 48,
                          color: AppColors.greyLight,
                        ),
                        if (isCancelled)
                          Positioned.fill(
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.red),
                                ),
                                child: const Icon(
                                  Icons.cancel,
                                  color: Colors.red,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: onViewDetails,
                      child: const Text(
                        '● View Ticket Details',
                        style: TextStyle(color: AppColors.orange, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Filters Bottom Sheet ────────────────────────────────────────
class _FiltersSheet extends StatefulWidget {
  final int initialCategory;
  const _FiltersSheet({this.initialCategory = 0});

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late int _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  final List<String> _categories = [
    'Bus Type',
    'Departure Time',
    'Arrival Time',
    'Ratings',
    'Pickup Points',
    'Drop Points',
    'Amenities',
    'Price',
  ];

  final Map<String, List<Map<String, dynamic>>> _filterOptions = {
    'Bus Type': [
      {'label': 'AC', 'icon': Icons.ac_unit, 'selected': false},
      {'label': 'Non AC', 'icon': Icons.air, 'selected': false},
      {'label': 'Sleeper', 'icon': Icons.airline_seat_flat, 'selected': false},
      {'label': 'Seater', 'icon': Icons.event_seat, 'selected': false},
      {
        'label': 'Semi Sleeper',
        'icon': Icons.airline_seat_recline_extra,
        'selected': false,
      },
      {'label': 'Volvo', 'icon': Icons.directions_bus, 'selected': false},
      {'label': 'Luxury', 'icon': Icons.star_border, 'selected': false},
      {'label': 'Express', 'icon': Icons.speed, 'selected': false},
    ],
    'Departure Time': [
      {'label': 'Before 6 AM', 'icon': Icons.wb_twilight, 'selected': false},
      {
        'label': '6 AM - 9 AM',
        'icon': Icons.wb_sunny_outlined,
        'selected': false,
      },
      {'label': '9 AM - 12 PM', 'icon': Icons.light_mode, 'selected': false},
      {'label': '12 PM - 3 PM', 'icon': Icons.sunny, 'selected': false},
      {'label': '3 PM - 6 PM', 'icon': Icons.wb_sunny, 'selected': false},
      {
        'label': '6 PM - 9 PM',
        'icon': Icons.nights_stay_outlined,
        'selected': false,
      },
      {
        'label': '9 PM - 12 AM',
        'icon': Icons.dark_mode_outlined,
        'selected': false,
      },
      {
        'label': 'After 12 AM',
        'icon': Icons.bedtime_outlined,
        'selected': false,
      },
    ],
    'Arrival Time': [
      {'label': 'Before 6 AM', 'icon': Icons.wb_twilight, 'selected': false},
      {
        'label': '6 AM - 9 AM',
        'icon': Icons.wb_sunny_outlined,
        'selected': false,
      },
      {'label': '9 AM - 12 PM', 'icon': Icons.light_mode, 'selected': false},
      {'label': '12 PM - 3 PM', 'icon': Icons.sunny, 'selected': false},
      {'label': '3 PM - 6 PM', 'icon': Icons.wb_sunny, 'selected': false},
      {
        'label': '6 PM - 9 PM',
        'icon': Icons.nights_stay_outlined,
        'selected': false,
      },
      {
        'label': '9 PM - 12 AM',
        'icon': Icons.dark_mode_outlined,
        'selected': false,
      },
      {
        'label': 'After 12 AM',
        'icon': Icons.bedtime_outlined,
        'selected': false,
      },
    ],
    'Ratings': [
      {'label': '5 Star', 'icon': Icons.star, 'selected': false},
      {'label': '4 Star & Above', 'icon': Icons.star_half, 'selected': false},
      {'label': '3 Star & Above', 'icon': Icons.star_border, 'selected': false},
      {
        'label': 'Top Rated',
        'icon': Icons.workspace_premium,
        'selected': false,
      },
      {
        'label': 'Most Reviewed',
        'icon': Icons.reviews_outlined,
        'selected': false,
      },
      {
        'label': 'New Operator',
        'icon': Icons.new_releases_outlined,
        'selected': false,
      },
      {
        'label': 'Popular Choice',
        'icon': Icons.thumb_up_alt_outlined,
        'selected': false,
      },
      {
        'label': 'Verified Bus',
        'icon': Icons.verified_outlined,
        'selected': false,
      },
    ],
    'Pickup Points': [
      {
        'label': 'Bus Stand',
        'icon': Icons.directions_bus_filled_outlined,
        'selected': false,
      },
      {
        'label': 'Railway Station',
        'icon': Icons.train_outlined,
        'selected': false,
      },
      {
        'label': 'Airport Road',
        'icon': Icons.flight_takeoff,
        'selected': false,
      },
      {'label': 'City Center', 'icon': Icons.location_city, 'selected': false},
      {
        'label': 'Main Circle',
        'icon': Icons.radio_button_checked,
        'selected': false,
      },
      {'label': 'Highway Point', 'icon': Icons.add_road, 'selected': false},
      {
        'label': 'College Road',
        'icon': Icons.school_outlined,
        'selected': false,
      },
      {
        'label': 'Hospital Junction',
        'icon': Icons.local_hospital_outlined,
        'selected': false,
      },
    ],
    'Drop Points': [
      {
        'label': 'Bus Stand',
        'icon': Icons.directions_bus_filled_outlined,
        'selected': false,
      },
      {
        'label': 'Railway Station',
        'icon': Icons.train_outlined,
        'selected': false,
      },
      {'label': 'Airport Road', 'icon': Icons.flight_land, 'selected': false},
      {'label': 'City Center', 'icon': Icons.location_city, 'selected': false},
      {
        'label': 'Main Circle',
        'icon': Icons.radio_button_checked,
        'selected': false,
      },
      {'label': 'Highway Point', 'icon': Icons.add_road, 'selected': false},
      {
        'label': 'College Road',
        'icon': Icons.school_outlined,
        'selected': false,
      },
      {
        'label': 'Hospital Junction',
        'icon': Icons.local_hospital_outlined,
        'selected': false,
      },
    ],
    'Amenities': [
      {'label': 'WiFi', 'icon': Icons.wifi, 'selected': false},
      {'label': 'Charging Point', 'icon': Icons.power, 'selected': false},
      {
        'label': 'Water Bottle',
        'icon': Icons.water_drop_outlined,
        'selected': false,
      },
      {'label': 'Blanket', 'icon': Icons.bed_outlined, 'selected': false},
      {
        'label': 'Reading Light',
        'icon': Icons.lightbulb_outline,
        'selected': false,
      },
      {'label': 'Live Tracking', 'icon': Icons.my_location, 'selected': false},
      {'label': 'Emergency Exit', 'icon': Icons.exit_to_app, 'selected': false},
      {'label': 'TV', 'icon': Icons.tv, 'selected': false},
    ],
    'Price': [
      {'label': 'Below ₹500', 'icon': Icons.currency_rupee, 'selected': false},
      {'label': '₹500 - ₹750', 'icon': Icons.currency_rupee, 'selected': false},
      {
        'label': '₹750 - ₹1000',
        'icon': Icons.currency_rupee,
        'selected': false,
      },
      {
        'label': '₹1000 - ₹1250',
        'icon': Icons.currency_rupee,
        'selected': false,
      },
      {
        'label': '₹1250 - ₹1500',
        'icon': Icons.currency_rupee,
        'selected': false,
      },
      {
        'label': '₹1500 - ₹2000',
        'icon': Icons.currency_rupee,
        'selected': false,
      },
      {'label': 'Above ₹2000', 'icon': Icons.currency_rupee, 'selected': false},
      {
        'label': 'Best Deals',
        'icon': Icons.local_offer_outlined,
        'selected': false,
      },
    ],
  };

  List<Map<String, dynamic>> get _currentOptions =>
      _filterOptions[_categories[_selectedCategory]] ?? [];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [const Text('Filters', style: AppTextStyles.heading2)],
            ),
          ),

          const AppDivider(),

          Expanded(
            child: Row(
              children: [
                // Left: category list
                Container(
                  width: 130,
                  color: AppColors.greyBg,
                  child: ListView.builder(
                    itemCount: _categories.length,
                    itemBuilder: (_, i) {
                      final isSelected = _selectedCategory == i;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.white
                                : AppColors.greyBg,
                            border: isSelected
                                ? const Border(
                                    left: BorderSide(
                                      color: AppColors.primaryDark,
                                      width: 3,
                                    ),
                                  )
                                : null,
                          ),
                          child: Text(
                            _categories[i],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? AppColors.primaryDark
                                  : AppColors.textGrey,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Right: options panel
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ListView(
                      children: _currentOptions.map((opt) {
                        return GestureDetector(
                          onTap: () => setState(
                            () => opt['selected'] = !opt['selected'],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: opt['selected']
                                          ? AppColors.primaryDark
                                          : AppColors.grey,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                    color: opt['selected']
                                        ? AppColors.primaryDark
                                        : AppColors.white,
                                  ),
                                  child: opt['selected']
                                      ? const Icon(
                                          Icons.check,
                                          color: Colors.white,
                                          size: 14,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 12),
                                Icon(
                                  opt['icon'] as IconData,
                                  size: 22,
                                  color: AppColors.textGrey,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    opt['label'],
                                    style: AppTextStyles.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom action buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        for (final options in _filterOptions.values) {
                          for (final option in options) {
                            option['selected'] = false;
                          }
                        }
                      });
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: AppColors.divider),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Clear Filter',
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppPrimaryButton(
                    text: 'Apply',
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool hasArrow;

  const _FilterChip({
    required this.icon,
    required this.label,
    required this.hasArrow,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textDark),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textDark),
        ),
        if (hasArrow)
          const Icon(
            Icons.keyboard_arrow_down,
            size: 16,
            color: AppColors.textDark,
          ),
      ],
    );
  }
}
