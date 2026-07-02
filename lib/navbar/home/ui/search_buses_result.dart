import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:speedy_serve_bus_booking/navbar/home/ui/select_seats.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import '../logic/search_buses_cubit.dart';

class SearchBusesResult extends StatelessWidget {
  final String fromLocation;
  final String toLocation;
  final String date;

  const SearchBusesResult({
    super.key,
    required this.fromLocation,
    required this.toLocation,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SearchBusesCubit()..searchBuses(fromLocation, toLocation, date),
      child: _SearchBusesResultBody(
        fromLocation: fromLocation,
        toLocation: toLocation,
        date: date,
      ),
    );
  }
}

class _SearchBusesResultBody extends StatefulWidget {
  final String fromLocation;
  final String toLocation;
  final String date;

  const _SearchBusesResultBody({
    required this.fromLocation,
    required this.toLocation,
    required this.date,
  });

  @override
  State<_SearchBusesResultBody> createState() => _SearchBusesResultBodyState();
}

class _SearchBusesResultBodyState extends State<_SearchBusesResultBody> {
  int _selectedDateIndex = 2;

  final List<Map<String, String>> _dates = [
    {'label': 'Fri,28 Apr'},
    {'label': 'Sat,29 Apr'},
    {'label': 'Sun,30 Apr'},
    {'label': 'Mon,01 May'},
    {'label': 'Tue,02 May'},
  ];

  // ── Filters bottom sheet ────────────────────────────────────
  void _showFiltersSheet(BuildContext context, {int initialCategory = 0}) {
    final cubit = context.read<SearchBusesCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _FiltersSheet(initialCategory: initialCategory),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchBusesCubit, SearchBusesState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBarWithBack(
            title: '${widget.fromLocation}-${widget.toLocation}',
          ),
          body: Column(
            children: [
              // Date tabs
              SizedBox(
                height: 46,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: _dates.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedDateIndex == index;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedDateIndex = index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          border: isSelected
                              ? const Border(
                                  bottom: BorderSide(
                                    color: AppColors.primaryDark,
                                    width: 2,
                                  ),
                                )
                              : null,
                        ),
                        child: Text(
                          _dates[index]['label']!,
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

              // Bus count
              if (state is SearchBusesLoaded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.directions_bus,
                        color: AppColors.primaryDark,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '45 Buses Found for this Trip',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

              // Bus list
              Expanded(
                child: state is SearchBusesLoading
                    ? const Center(child: CircularProgressIndicator())
                    : state is SearchBusesLoaded
                    ? ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        itemCount: state.buses.length,
                        itemBuilder: (context, index) {
                          final bus = state.buses[index];
                          return _BusCard(
                            bus: bus,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SelectSeats(busData: bus),
                              ),
                            ),
                          );
                        },
                      )
                    : const SizedBox(),
              ),
            ],
          ),

          // Bottom filter bar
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
                // Filters → opens bottom sheet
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
      },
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
                      context.read<SearchBusesCubit>().filterBuses([]);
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
                    onTap: () {
                      final selectedTypes = _filterOptions['Bus Type']!
                          .where((o) => o['selected'] == true)
                          .map((o) => o['label'] as String)
                          .toList();
                      context.read<SearchBusesCubit>().filterBuses(
                        selectedTypes,
                      );
                      Navigator.pop(context);
                    },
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

// ── Bus Card ────────────────────────────────────────────────────
class _BusCard extends StatelessWidget {
  final Map<String, dynamic> bus;
  final VoidCallback onTap;

  const _BusCard({required this.bus, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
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
                Row(
                  children: [
                    Text(bus['departureTime'], style: AppTextStyles.timeLarge),
                    const SizedBox(width: 6),
                    const Icon(Icons.circle, color: AppColors.green, size: 8),
                    const SizedBox(width: 4),
                    Text(
                      ' ${bus['duration']} ',
                      style: AppTextStyles.bodySmall,
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.circle, color: Colors.blue, size: 8),
                    const SizedBox(width: 6),
                    Text(bus['arrivalTime'], style: AppTextStyles.timeLarge),
                  ],
                ),
                Text(bus['price'], style: AppTextStyles.priceLarge),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              bus['name'],
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(bus['type'], style: AppTextStyles.bodySmall),
            const SizedBox(height: 8),
            RatingBadge(rating: bus['rating']),
            const AppDivider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${bus['sleeperSeats']} Seats',
                      style: AppTextStyles.bodySmall,
                    ),
                    const Text(
                      'Sleeper',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${bus['semiSleeperSeats']} Seats',
                      style: AppTextStyles.bodySmall,
                    ),
                    const Text(
                      'SemiSleeper',
                      style: TextStyle(fontSize: 11, color: AppColors.textGrey),
                    ),
                  ],
                ),
                Row(
                  children: [
                    if (bus['hasWifi'])
                      const Icon(Icons.wifi, size: 18, color: AppColors.grey),
                    const SizedBox(width: 4),
                    const Icon(Icons.tv, size: 18, color: AppColors.grey),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.electrical_services,
                      size: 18,
                      color: AppColors.grey,
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.location_on,
                      size: 18,
                      color: AppColors.grey,
                    ),
                  ],
                ),
                Text(
                  '${bus['totalSeats']} Seats',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ],
        ),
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
