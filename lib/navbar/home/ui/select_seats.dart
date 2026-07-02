import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import 'enter_passenger_details.dart';
import 'bus_rating_and_review.dart';

// ignore_for_file: dead_code, unused_element, unused_element_parameter

// ─── Cubit ───────────────────────────────────────────────────
abstract class SelectSeatsState {}

class SelectSeatsInitial extends SelectSeatsState {}

class SelectSeatsUpdated extends SelectSeatsState {
  final List<SeatModel> seats;
  final List<int> selectedSeats;
  final String? pickupPoint;
  final String? droppingPoint;
  final bool isUpperBerth;

  SelectSeatsUpdated({
    required this.seats,
    required this.selectedSeats,
    this.pickupPoint,
    this.droppingPoint,
    this.isUpperBerth = false,
  });
}

class SelectSeatsCubit extends Cubit<SelectSeatsState> {
  SelectSeatsCubit() : super(SelectSeatsInitial());

  List<SeatModel> _seats = [];
  List<int> _selectedSeats = [];
  String? _pickupPoint;
  String? _droppingPoint;
  bool _isUpperBerth = false;

  // busType drives isSleeper flag per seat:
  // 'Sleeper'     → all seats isSleeper=true  (tall rectangle berths)
  // 'Semi Sleeper'→ alternating: sleeper rect + chair rows
  // 'Seater'/'AC' → all seats isSleeper=false (chair icons)
  void initSeats(String busType) {
    final lower = busType.toLowerCase();
    final isSemiSleeper = lower.contains('semi');
    final isSleeper = !isSemiSleeper && lower.contains('sleeper');
    // everything else = seater

    _seats = List.generate(36, (i) {
      final seatNum = i + 1;
      SeatStatus status = SeatStatus.available;
      if ([5, 6, 9, 10].contains(seatNum)) status = SeatStatus.booked;
      if ([7, 8].contains(seatNum)) status = SeatStatus.forLadies;

      // isSleeper flag per seat
      bool seatIsSleeper;
      if (isSleeper) {
        seatIsSleeper = true; // select_seats_2: all berths
      } else if (isSemiSleeper) {
        // select_seats_1: in each group of 3 per row,
        // first seat in row = sleeper rect, next 2 = chair
        seatIsSleeper = (i % 3 == 0);
      } else {
        seatIsSleeper = false; // select_seats_3: all chairs
      }

      return SeatModel(
        number: seatNum,
        status: status,
        isSleeper: seatIsSleeper,
      );
    });
    _selectedSeats = [];
    _emitUpdated();
  }

  void toggleSeat(int seatNumber) {
    final index = _seats.indexWhere((s) => s.number == seatNumber);
    if (index == -1) return;
    final seat = _seats[index];
    if (seat.status == SeatStatus.booked ||
        seat.status == SeatStatus.forLadies) {
      return;
    }

    if (seat.status == SeatStatus.selected) {
      _seats[index] = seat.copyWith(status: SeatStatus.available);
      _selectedSeats.remove(seatNumber);
    } else if (seat.status == SeatStatus.available) {
      if (_selectedSeats.length >= 6) return;
      _seats[index] = seat.copyWith(status: SeatStatus.selected);
      _selectedSeats.add(seatNumber);
    }
    _emitUpdated();
  }

  void toggleBerth(bool isUpper) {
    _isUpperBerth = isUpper;
    _emitUpdated();
  }

  void setPickupPoint(String point) {
    _pickupPoint = point;
    _emitUpdated();
  }

  void setDroppingPoint(String point) {
    _droppingPoint = point;
    _emitUpdated();
  }

  void _emitUpdated() {
    emit(
      SelectSeatsUpdated(
        seats: List.from(_seats),
        selectedSeats: List.from(_selectedSeats),
        pickupPoint: _pickupPoint,
        droppingPoint: _droppingPoint,
        isUpperBerth: _isUpperBerth,
      ),
    );
  }
}

// ─── Models ──────────────────────────────────────────────────
enum SeatStatus { available, selected, booked, forLadies, ladiesBooked }

class SeatModel {
  final int number;
  final SeatStatus status;
  final bool isSleeper; // true = tall rectangle berth, false = chair icon

  const SeatModel({
    required this.number,
    required this.status,
    this.isSleeper = false,
  });

  SeatModel copyWith({SeatStatus? status}) => SeatModel(
    number: number,
    status: status ?? this.status,
    isSleeper: isSleeper,
  );
}

// ─── UI ──────────────────────────────────────────────────────
class SelectSeats extends StatelessWidget {
  final Map<String, dynamic> busData;

  const SelectSeats({super.key, required this.busData});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          SelectSeatsCubit()..initSeats(busData['type'] ?? 'Semi Sleeper'),
      child: _SelectSeatsBody(busData: busData),
    );
  }
}

class _SelectSeatsBody extends StatefulWidget {
  final Map<String, dynamic> busData;
  const _SelectSeatsBody({required this.busData});

  @override
  State<_SelectSeatsBody> createState() => _SelectSeatsBodyState();
}

class _SelectSeatsBodyState extends State<_SelectSeatsBody> {
  // ── Pickup point bottom sheet ──────────────────────────────
  final List<Map<String, String>> _pickupPoints = [
    {'name': 'Visakhapatnam', 'time': '10:05 AM'},
    {'name': 'Dwaraka Nagar, Visakhapatnam', 'time': '10:15 AM'},
    {'name': 'Maddilapalem, Visakhapatnam', 'time': '10:25 AM'},
    {'name': 'MVP Colony, Visakhapatnam', 'time': '10:35 AM'},
  ];

  final List<Map<String, String>> _droppingPoints = [
    {'name': 'Bangalore', 'time': '06:00 PM'},
    {'name': 'Majestic, Bangalore', 'time': '06:15 PM'},
    {'name': 'Silk Board, Bangalore', 'time': '06:35 PM'},
    {'name': 'Electronic City, Bangalore', 'time': '06:50 PM'},
  ];

  void _showPickupSheet(BuildContext ctx) {
    final cubit = ctx.read<SelectSeatsCubit>();
    String? tempSelected;

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const Text('Set Pickup Point', style: AppTextStyles.heading3),
                  const SizedBox(height: 16),
                  ..._pickupPoints.map((pt) {
                    final isSelected = tempSelected == pt['name'];
                    return Column(
                      children: [
                        GestureDetector(
                          onTap: () =>
                              setSheetState(() => tempSelected = pt['name']),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pt['name']!,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      pt['time']!,
                                      style: AppTextStyles.bodySmall,
                                    ),
                                  ],
                                ),
                                Container(
                                  width: 22,
                                  height: 22,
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
                                          color: Colors.white,
                                          size: 14,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const AppDivider(),
                      ],
                    );
                  }),
                  const SizedBox(height: 12),
                  AppPrimaryButton(
                    text: 'Confirm Pickup',
                    onTap: () {
                      if (tempSelected != null) {
                        cubit.setPickupPoint(tempSelected!);
                      }
                      Navigator.pop(ctx);
                      Future.delayed(const Duration(milliseconds: 300), () {
                        if (!ctx.mounted) return;
                        if (cubit.state is SelectSeatsUpdated) {
                          if ((cubit.state as SelectSeatsUpdated)
                                  .droppingPoint ==
                              null) {
                            _showDroppingSheet(ctx);
                          }
                        }
                      });
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDroppingSheet(BuildContext ctx) {
    final cubit = ctx.read<SelectSeatsCubit>();
    String? tempSelected;

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  const Text(
                    'Set Dropping Point',
                    style: AppTextStyles.heading3,
                  ),
                  const SizedBox(height: 16),
                  ..._droppingPoints.map((pt) {
                    final isSelected = tempSelected == pt['name'];
                    return Column(
                      children: [
                        GestureDetector(
                          onTap: () =>
                              setSheetState(() => tempSelected = pt['name']),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pt['name']!,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      pt['time']!,
                                      style: AppTextStyles.bodySmall,
                                    ),
                                  ],
                                ),
                                Container(
                                  width: 22,
                                  height: 22,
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
                                          color: Colors.white,
                                          size: 14,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const AppDivider(),
                      ],
                    );
                  }),
                  const SizedBox(height: 12),
                  AppPrimaryButton(
                    text: 'Confirm Dropping Point',
                    onTap: () {
                      if (tempSelected != null) {
                        cubit.setDroppingPoint(tempSelected!);
                      }
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ── helper: detect bus type ───────────────────────────────
  bool get _isSeater {
    final t = (widget.busData['type'] ?? '').toString().toLowerCase();
    return t.contains('seater') ||
        t.contains('sitting') ||
        (!t.contains('sleeper') && t.contains('ac') && !t.contains('semi'));
  }

  bool get _isSemiSleeper {
    final t = (widget.busData['type'] ?? '').toString().toLowerCase();
    return t.contains('semi') && t.contains('sleeper');
  }

  bool get _hasBerths {
    final t = (widget.busData['type'] ?? '').toString().toLowerCase();
    return t.contains('sleeper'); // covers both Sleeper & Semi Sleeper
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectSeatsCubit, SelectSeatsState>(
      builder: (context, state) {
        if (state is! SelectSeatsUpdated) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final selectedSeats = state.selectedSeats;
        final totalPrice = selectedSeats.length * 167;
        final seatLabel = selectedSeats.isEmpty
            ? 'No seats selected'
            : 'Seat No.${selectedSeats.map((s) => s.toString().padLeft(2, '0')).join(',')}';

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
            title: Column(
              children: [
                Text(
                  widget.busData['name'] ?? 'Shamoli Travels',
                  style: AppTextStyles.appBarTitle,
                ),
                Text(
                  '${widget.busData['type'] ?? 'Non AC Sleeper'}, ${widget.busData['departureTime'] ?? '10:00 AM'}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            centerTitle: true,
            actions: [
              GestureDetector(
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => DraggableScrollableSheet(
                    initialChildSize: 0.88,
                    minChildSize: 0.5,
                    maxChildSize: 0.95,
                    expand: false,
                    builder: (_, scrollController) => BusRatingAndReview(
                      busData: widget.busData,
                      scrollController: scrollController,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.directions_bus_outlined,
                        size: 20,
                        color: AppColors.primaryDark,
                      ),
                      Text(
                        'Bus Details',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Legend row
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
                child: Row(
                  children: [
                    _LegendItem(
                      color: AppColors.white,
                      label: 'Available',
                      hasBorder: true,
                    ),
                    const SizedBox(width: 10),
                    _LegendItem(
                      color: Colors.pink.shade100,
                      label: 'For Ladies',
                      hasBorder: true,
                      icon: Icons.person,
                    ),
                    const SizedBox(width: 10),
                    _LegendItem(color: AppColors.primaryDark, label: 'Booking'),
                    const SizedBox(width: 10),
                    _LegendItem(
                      color: Colors.grey.shade300,
                      label: 'Booked',
                      hasX: true,
                    ),
                    const SizedBox(width: 10),
                    _LegendItem(
                      color: Colors.pink.shade200,
                      label: 'Ladies Booked',
                      hasX: true,
                    ),
                  ],
                ),
              ),

              // Berth toggle — only for Sleeper & Semi Sleeper buses
              if (false && _hasBerths)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context
                              .read<SelectSeatsCubit>()
                              .toggleBerth(false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: !state.isUpperBerth
                                  ? AppColors.white
                                  : AppColors.greyBg,
                              border: Border.all(color: AppColors.divider),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(8),
                                bottomLeft: Radius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Lower Berth',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: !state.isUpperBerth
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => context
                              .read<SelectSeatsCubit>()
                              .toggleBerth(true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: state.isUpperBerth
                                  ? AppColors.white
                                  : AppColors.greyBg,
                              border: Border.all(color: AppColors.divider),
                              borderRadius: const BorderRadius.only(
                                topRight: Radius.circular(8),
                                bottomRight: Radius.circular(8),
                              ),
                            ),
                            child: Text(
                              'Upper Berth',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: state.isUpperBerth
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 8),

              // Seat map — 3 possible layouts based on bus type
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                    decoration: BoxDecoration(
                      color: AppColors.greyBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        if (_hasBerths) ...[
                          _BerthToggle(
                            isUpperBerth: state.isUpperBerth,
                            onLowerTap: () => context
                                .read<SelectSeatsCubit>()
                                .toggleBerth(false),
                            onUpperTap: () => context
                                .read<SelectSeatsCubit>()
                                .toggleBerth(true),
                          ),
                          const SizedBox(height: 14),
                        ],
                        _isSeater
                            // ── select_seats_3: Seater — single deck all chairs ──
                            ? _SittingLayout(
                                seats: state.seats,
                                onSeatTap: (n) => context
                                    .read<SelectSeatsCubit>()
                                    .toggleSeat(n),
                              )
                            : (state.isUpperBerth
                                  // ── Upper berth tab → single deck chairs view ──
                                  ? _BerthDeckLayout(
                                      seats: state.seats.skip(18).toList(),
                                      onSeatTap: (n) => context
                                          .read<SelectSeatsCubit>()
                                          .toggleSeat(n),
                                      leftSleeper: true,
                                      rightSleeper: true,
                                    )
                                  // ── select_seats_1 (Semi Sleeper) or
                                  //    select_seats_2 (Sleeper) — double deck ──
                                  : _BerthDeckLayout(
                                      seats: state.seats.take(18).toList(),
                                      onSeatTap: (n) => context
                                          .read<SelectSeatsCubit>()
                                          .toggleSeat(n),
                                      leftSleeper: true,
                                      rightSleeper: !_isSemiSleeper,
                                    )),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Bottom bar
          bottomNavigationBar: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(color: AppColors.primaryDark),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '₹$totalPrice',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      seatLabel,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: selectedSeats.isEmpty
                      ? null
                      : () {
                          if (state.pickupPoint == null && !_isSeater) {
                            _showPickupSheet(context);
                            return;
                          }
                          if (state.droppingPoint == null && !_isSeater) {
                            _showDroppingSheet(context);
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EnterPassengerDetails(
                                busData: {
                                  ...widget.busData,
                                  'selectedSeats': selectedSeats,
                                  'pickupPoint': state.pickupPoint,
                                  'droppingPoint': state.droppingPoint,
                                  'totalPrice': totalPrice,
                                },
                              ),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryDark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Proceed Now',
                    style: TextStyle(fontWeight: FontWeight.bold),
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

// ── Double deck layout ────────────────────────────────────────
// select_seats_1 (Semi Sleeper): mix of rectangle berths + chair icons
// select_seats_2 (Sleeper)     : all rectangle berths
class _BerthDeckLayout extends StatelessWidget {
  final List<SeatModel> seats;
  final Function(int) onSeatTap;
  final bool leftSleeper;
  final bool rightSleeper;

  const _BerthDeckLayout({
    required this.seats,
    required this.onSeatTap,
    required this.leftSleeper,
    required this.rightSleeper,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.greyBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: 30, height: 52),
                SizedBox(width: 34),
                SizedBox(width: 30, height: 52),
                SizedBox(width: 10),
                _SteeringIcon(),
              ],
            ),
          ),
          ...List.generate((seats.length / 3).ceil(), (rowIndex) {
            final rowSeats = seats.skip(rowIndex * 3).take(3).toList();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (rowSeats.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 34),
                      child: _SeatWidget(
                        seat: rowSeats[0],
                        onTap: onSeatTap,
                        forceSleeper: leftSleeper,
                      ),
                    ),
                  if (rowSeats.length > 1)
                    _SeatWidget(
                      seat: rowSeats[1],
                      onTap: onSeatTap,
                      forceSleeper: rightSleeper,
                    ),
                  if (rowSeats.length > 2) ...[
                    const SizedBox(width: 10),
                    _SeatWidget(
                      seat: rowSeats[2],
                      onTap: onSeatTap,
                      forceSleeper: rightSleeper,
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _BerthToggle extends StatelessWidget {
  final bool isUpperBerth;
  final VoidCallback onLowerTap;
  final VoidCallback onUpperTap;

  const _BerthToggle({
    required this.isUpperBerth,
    required this.onLowerTap,
    required this.onUpperTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onLowerTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: !isUpperBerth ? AppColors.white : AppColors.greyBg,
                border: Border.all(color: AppColors.divider),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
              ),
              child: Text(
                'Lower Berth',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: !isUpperBerth
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTap: onUpperTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: isUpperBerth ? AppColors.white : AppColors.greyBg,
                border: Border.all(color: AppColors.divider),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Text(
                'Upper Berth',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isUpperBerth
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DoubleDeckLayout extends StatelessWidget {
  final List<SeatModel> seats;
  final Function(int) onSeatTap;
  final VoidCallback onPickupTap;
  final VoidCallback onDroppingTap;
  final String? pickupPoint;
  final String? droppingPoint;

  const _DoubleDeckLayout({
    required this.seats,
    required this.onSeatTap,
    required this.onPickupTap,
    required this.onDroppingTap,
    this.pickupPoint,
    this.droppingPoint,
  });

  @override
  Widget build(BuildContext context) {
    final lowerSeats = seats.take(18).toList();
    final upperSeats = seats.skip(18).toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Lower berth panel
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(right: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.greyBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_buildSeatRows(lowerSeats, showSteering: true)],
            ),
          ),
        ),

        // Upper berth panel
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(left: 4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.greyBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_buildSeatRows(upperSeats, showSteering: true)],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSeatRows(List<SeatModel> rowSeats, {bool showSteering = false}) {
    final rows = <Widget>[];
    if (showSteering) {
      rows.add(
        const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(width: 30, height: 52),
              SizedBox(width: 30, height: 52),
              _SteeringIcon(),
            ],
          ),
        ),
      );
    }
    for (int i = 0; i < rowSeats.length; i += 3) {
      final chunk = rowSeats.skip(i).take(3).toList();
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: chunk
                .map((s) => _SeatWidget(seat: s, onTap: onSeatTap))
                .toList(),
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

// ── Single deck layout ────────────────────────────────────────
// select_seats_3 (Seater): all chair icons, 1 left + aisle + 2 right
class _SittingLayout extends StatelessWidget {
  final List<SeatModel> seats;
  final Function(int) onSeatTap;

  const _SittingLayout({required this.seats, required this.onSeatTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 36, height: 40),
              SizedBox(width: 24),
              SizedBox(width: 36, height: 40),
              SizedBox(width: 8),
              _SteeringIcon(),
            ],
          ),
        ),
        ...List.generate((seats.length / 4).ceil(), (rowIndex) {
          final rowSeats = seats.skip(rowIndex * 4).take(4).toList();
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (rowSeats.isNotEmpty)
                  _SeatWidget(seat: rowSeats[0], onTap: onSeatTap),
                if (rowSeats.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(left: 8, right: 28),
                    child: _SeatWidget(seat: rowSeats[1], onTap: onSeatTap),
                  ),
                if (rowSeats.length > 2)
                  _SeatWidget(seat: rowSeats[2], onTap: onSeatTap),
                if (rowSeats.length > 3) ...[
                  const SizedBox(width: 8),
                  _SeatWidget(seat: rowSeats[3], onTap: onSeatTap),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }
}

// ── Individual seat widget ────────────────────────────────────
// isSleeper=true  → tall rectangle (berth)
// isSleeper=false → square with chair icon
class _SteeringIcon extends StatelessWidget {
  const _SteeringIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 40,
      alignment: Alignment.center,
      child: CustomPaint(
        size: const Size(30, 30),
        painter: _SteeringWheelPainter(color: AppColors.grey),
      ),
    );
  }
}

class _SteeringWheelPainter extends CustomPainter {
  final Color color;

  const _SteeringWheelPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final hubPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, 3.2, hubPaint);

    canvas.drawLine(center, Offset(center.dx, center.dy + radius - 2), paint);
    canvas.drawLine(
      center,
      Offset(center.dx - radius * 0.75, center.dy + radius * 0.25),
      paint,
    );
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.75, center.dy + radius * 0.25),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SteeringWheelPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _SeatWidget extends StatelessWidget {
  final SeatModel seat;
  final Function(int) onTap;
  final bool? forceSleeper;

  const _SeatWidget({
    required this.seat,
    required this.onTap,
    this.forceSleeper,
  });

  Color get _bgColor {
    switch (seat.status) {
      case SeatStatus.selected:
        return AppColors.primaryDark;
      case SeatStatus.booked:
        return Colors.grey.shade300;
      case SeatStatus.forLadies:
        return Colors.pink.shade100;
      case SeatStatus.ladiesBooked:
        return Colors.pink.shade200;
      case SeatStatus.available:
        return AppColors.white;
    }
  }

  Color get _borderColor {
    switch (seat.status) {
      case SeatStatus.selected:
        return AppColors.primaryDark;
      case SeatStatus.booked:
        return Colors.grey.shade400;
      case SeatStatus.forLadies:
        return Colors.pink;
      case SeatStatus.ladiesBooked:
        return Colors.pink.shade400;
      case SeatStatus.available:
        return AppColors.divider;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBooked =
        seat.status == SeatStatus.booked ||
        seat.status == SeatStatus.ladiesBooked;

    final displaySleeper = forceSleeper ?? seat.isSleeper;
    final double width = displaySleeper ? 30.0 : 36.0;
    final double height = displaySleeper ? 52.0 : 40.0;
    final double radius = displaySleeper ? 4.0 : 8.0;

    return GestureDetector(
      onTap: () => onTap(seat.number),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: _borderColor, width: 1.5),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (!displaySleeper && !isBooked)
              Icon(
                Icons.airline_seat_recline_normal,
                size: 23,
                color: seat.status == SeatStatus.selected
                    ? Colors.white
                    : AppColors.grey,
              ),
            // Booked X mark
            if (isBooked)
              Text(
                '✕',
                style: TextStyle(
                  color: seat.status == SeatStatus.ladiesBooked
                      ? Colors.pink.shade700
                      : Colors.grey,
                  fontSize: displaySleeper ? 16 : 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            // For ladies icon badge
            if (seat.status == SeatStatus.forLadies)
              Positioned(
                top: 2,
                right: 2,
                child: Icon(
                  Icons.person,
                  size: 10,
                  color: Colors.pink.shade700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Legend item ───────────────────────────────────────────────
class _SittingSeatPainter extends CustomPainter {
  final Color color;

  const _SittingSeatPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;

    final back = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.18,
        1,
        size.width * 0.64,
        size.height * 0.42,
      ),
      const Radius.circular(5),
    );
    final base = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.12,
        size.height * 0.38,
        size.width * 0.76,
        size.height * 0.36,
      ),
      const Radius.circular(5),
    );

    canvas.drawRRect(back, fillPaint);
    canvas.drawRRect(back, paint);
    canvas.drawRRect(base, fillPaint);
    canvas.drawRRect(base, paint);
    canvas.drawLine(
      Offset(size.width * 0.2, size.height * 0.78),
      Offset(size.width * 0.2, size.height - 2),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.8, size.height * 0.78),
      Offset(size.width * 0.8, size.height - 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SittingSeatPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _SleeperSeatPainter extends CustomPainter {
  final Color color;

  const _SleeperSeatPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    final pillow = RRect.fromRectAndRadius(
      Rect.fromLTWH(3, 3, size.width - 6, size.height * 0.24),
      const Radius.circular(4),
    );
    final blanket = RRect.fromRectAndRadius(
      Rect.fromLTWH(3, size.height * 0.36, size.width - 6, size.height * 0.52),
      const Radius.circular(4),
    );

    canvas.drawRRect(pillow, fillPaint);
    canvas.drawRRect(pillow, paint);
    canvas.drawRRect(blanket, paint);
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.38),
      Offset(size.width * 0.5, size.height * 0.84),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _SleeperSeatPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool hasBorder;
  final bool hasX;
  final IconData? icon;

  const _LegendItem({
    required this.color,
    required this.label,
    this.hasBorder = false,
    this.hasX = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: hasBorder ? Border.all(color: AppColors.divider) : null,
          ),
          child: hasX
              ? const Center(
                  child: Text(
                    '✕',
                    style: TextStyle(fontSize: 8, color: Colors.grey),
                  ),
                )
              : icon != null
              ? Icon(icon, size: 10, color: Colors.pink.shade700)
              : null,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
        ),
      ],
    );
  }
}
