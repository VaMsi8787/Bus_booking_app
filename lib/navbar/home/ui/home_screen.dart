import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import '../logic/home_cubit.dart';
import '../../home/ui/search_buses_result.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit()..loadHome(),
      child: const _HomeScreenBody(),
    );
  }
}

class _HomeScreenBody extends StatefulWidget {
  const _HomeScreenBody();

  @override
  State<_HomeScreenBody> createState() => _HomeScreenBodyState();
}

class _HomeScreenBodyState extends State<_HomeScreenBody> {
  final _fromController = TextEditingController(text: 'Visakhapatnam');
  final _toController = TextEditingController(text: 'Bangalore');
  int _selectedDateIndex = 0;
  int _currentOfferPage = 0;
  late final List<DateTime> _dateOptions;
  late DateTime _selectedDate;

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _selectedDate = DateTime(today.year, today.month, today.day);
    _dateOptions = List.generate(
      4,
      (index) => _selectedDate.add(Duration(days: index)),
    );
  }

  String _formatSearchDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')} ${_months[date.month - 1]}';
  }

  void _swapLocations() {
    FocusScope.of(context).unfocus();
    final fromText = _fromController.text;
    final toText = _toController.text;

    setState(() {
      _fromController.value = TextEditingValue(
        text: toText,
        selection: TextSelection.collapsed(offset: toText.length),
      );
      _toController.value = TextEditingValue(
        text: fromText,
        selection: TextSelection.collapsed(offset: fromText.length),
      );
    });
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final firstDate = DateTime(today.year, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: firstDate,
      lastDate: DateTime(firstDate.year, firstDate.month + 3, firstDate.day),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _selectedDateIndex = -1;
      });
    }
  }

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
      listener: (context, state) {
        if (state is BusSearchTriggered) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SearchBusesResult(
                fromLocation: state.fromLocation,
                toLocation: state.toLocation,
                date: state.date,
              ),
            ),
          );
          context.read<HomeCubit>().loadHome();
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with bus illustration
                  Container(
                    color: AppColors.background,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Text('Hi, Jonny', style: AppTextStyles.heading2),
                  ),

                  // Bus illustration
                  Container(
                    height: 130,
                    color: AppColors.background,
                    child: Center(
                      child: Image.asset(
                        'assets/images/home_screen.png',
                        width: 320,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.directions_bus,
                          size: 100,
                          color: AppColors.lightBlue,
                        ),
                      ),
                    ),
                  ),

                  // Search Card
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 122,
                          child: Stack(
                            alignment: Alignment.centerRight,
                            children: [
                              Column(
                                children: [
                                  _LocationField(
                                    hint: 'From Location',
                                    controller: _fromController,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(10),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  _LocationField(
                                    hint: 'To Location',
                                    controller: _toController,
                                    borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(10),
                                    ),
                                  ),
                                ],
                              ),
                              Positioned(
                                right: 10,
                                child: GestureDetector(
                                  onTap: _swapLocations,
                                  child: Container(
                                    width: 40,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryDark,
                                      borderRadius: BorderRadius.circular(14),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.12,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.swap_vert,
                                      color: Colors.white,
                                      size: 23,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Date selector
                        SizedBox(
                          height: 64,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _dateOptions.length + 1,
                            itemBuilder: (context, index) {
                              if (index == _dateOptions.length) {
                                return GestureDetector(
                                  onTap: _pickDate,
                                  child: const _CalendarButton(),
                                );
                              }
                              final date = _dateOptions[index];
                              final isSelected = _selectedDateIndex == index;
                              return GestureDetector(
                                onTap: () => setState(() {
                                  _selectedDateIndex = index;
                                  _selectedDate = date;
                                }),
                                child: Container(
                                  width: 64,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryDark
                                        : AppColors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryDark
                                          : AppColors.divider,
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        date.day.toString().padLeft(2, '0'),
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected
                                              ? Colors.white
                                              : AppColors.textDark,
                                        ),
                                      ),
                                      Text(
                                        _months[date.month - 1],
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isSelected
                                              ? Colors.white70
                                              : AppColors.textGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 14),

                        AppPrimaryButton(
                          text: 'SEARCH',
                          onTap: () {
                            context.read<HomeCubit>().searchBuses(
                              fromLocation: _fromController.text.isEmpty
                                  ? 'Visakhapatnam'
                                  : _fromController.text,
                              toLocation: _toController.text.isEmpty
                                  ? 'Bangalore'
                                  : _toController.text,
                              date: _formatSearchDate(_selectedDate),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Suggested Destinations
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Suggested Destinations for you...',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (state is HomeLoaded)
                    SizedBox(
                      height: 90,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: state.suggestedDestinations.length,
                        itemBuilder: (context, index) {
                          final dest = state.suggestedDestinations[index];
                          return Container(
                            width: 130,
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  dest['city'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  dest['price'],
                                  style: const TextStyle(
                                    color: AppColors.primaryDark,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryDark,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    dest['buses'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Offers
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Offers for you...',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 190,
                    child: PageView.builder(
                      padEnds: false,
                      controller: PageController(viewportFraction: 0.88),
                      onPageChanged: (index) {
                        setState(() => _currentOfferPage = index);
                      },
                      itemCount: 2,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: EdgeInsets.only(
                            left: index == 0 ? 16 : 0,
                            right: 16,
                          ),
                          decoration: BoxDecoration(
                            color: index == 0
                                ? AppColors.primaryDark
                                : const Color(0xFF8A4A18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Stack(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white24,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'NEW',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Best\nIn Offer Zone',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Get flat 75% Offer',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const Spacer(),
                                  Row(
                                    children: [
                                      _OfferActionButton(
                                        text: 'BOOK NOW',
                                        filled: true,
                                        onTap: () {},
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Icon(
                                  Icons.directions_bus,
                                  color: Colors.white24,
                                  size: 64,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: Colors.amber,
                                    borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(12),
                                      bottomLeft: Radius.circular(8),
                                    ),
                                  ),
                                  child: const Text(
                                    'NEW',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(2, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentOfferPage == index
                              ? AppColors.primaryDark
                              : AppColors.greyLight,
                          shape: BoxShape.circle,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LocationField extends StatelessWidget {
  final String hint;
  final TextEditingController controller;
  final BorderRadius? borderRadius;

  const _LocationField({
    required this.hint,
    required this.controller,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.greyBg,
        borderRadius: borderRadius ?? BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            hint.toLowerCase().startsWith('from')
                ? Icons.my_location
                : Icons.location_on_outlined,
            size: 20,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.labelGrey,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.only(top: 14, bottom: 14),
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _CalendarButton extends StatelessWidget {
  const _CalendarButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_month, size: 22, color: AppColors.textGrey),
          Text(
            'Calendar',
            style: TextStyle(fontSize: 9, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }
}

class _OfferActionButton extends StatelessWidget {
  final String text;
  final bool filled;
  final VoidCallback onTap;

  const _OfferActionButton({
    required this.text,
    required this.onTap,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: filled ? Colors.white : Colors.transparent,
          border: Border.all(color: Colors.white),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: filled ? AppColors.primaryDark : Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
