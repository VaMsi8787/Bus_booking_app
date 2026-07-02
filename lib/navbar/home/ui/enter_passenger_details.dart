import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import 'payment_options.dart';

// ─── Cubit ───────────────────────────────────────────────────
abstract class PassengerState {}

class PassengerInitial extends PassengerState {}

class PassengerValidated extends PassengerState {}

class PassengerError extends PassengerState {
  final String message;
  PassengerError(this.message);
}

class PassengerCubit extends Cubit<PassengerState> {
  PassengerCubit() : super(PassengerInitial());

  void validateAndProceed({
    required String email,
    required String mobile,
    required List<Map<String, dynamic>> passengers,
  }) {
    if (email.isEmpty || mobile.isEmpty) {
      emit(PassengerError('Please fill contact info'));
      return;
    }
    emit(PassengerValidated());
  }
}

// ─── UI ──────────────────────────────────────────────────────
class EnterPassengerDetails extends StatelessWidget {
  final Map<String, dynamic> busData;
  const EnterPassengerDetails({super.key, required this.busData});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PassengerCubit(),
      child: _EnterPassengerBody(busData: busData),
    );
  }
}

class _EnterPassengerBody extends StatefulWidget {
  final Map<String, dynamic> busData;
  const _EnterPassengerBody({required this.busData});

  @override
  State<_EnterPassengerBody> createState() => _EnterPassengerBodyState();
}

class _EnterPassengerBodyState extends State<_EnterPassengerBody> {
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  Map<String, String>? _appliedCoupon;

  late List<Map<String, dynamic>> _passengers;

  @override
  void initState() {
    super.initState();
    // Build passenger list from selected seats passed by select_seats.dart
    final selectedSeats =
        (widget.busData['selectedSeats'] as List?)?.cast<int>() ?? [3, 4];
    _passengers = selectedSeats
        .map(
          (seatNum) => {
            'seat': 'Seat No: ${seatNum.toString().padLeft(2, '0')}',
            'nameController': TextEditingController(),
            'ageController': TextEditingController(),
            'gender': 'Male',
          },
        )
        .toList();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _mobileController.dispose();
    for (var p in _passengers) {
      (p['nameController'] as TextEditingController).dispose();
      (p['ageController'] as TextEditingController).dispose();
    }
    super.dispose();
  }

  // ── Add Passenger bottom sheet ──────────────────────────────
  void _showAddPassengerSheet(BuildContext ctx, int passengerIndex) {
    final nameCtrl = TextEditingController();
    final ageCtrl = TextEditingController();
    String selectedGender = 'Male';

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
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 32,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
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
                    'Add Passenger Details',
                    style: AppTextStyles.heading3,
                  ),
                  const SizedBox(height: 20),

                  // Name field
                  AppInputField(hint: 'Name', controller: nameCtrl),
                  const SizedBox(height: 12),

                  // Age + Gender row
                  Row(
                    children: [
                      Expanded(
                        child: AppInputField(
                          hint: 'Age',
                          controller: ageCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      _GenderToggle(
                        selected: selectedGender,
                        onChanged: (val) =>
                            setSheetState(() => selectedGender = val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Add Now button
                  AppPrimaryButton(
                    text: 'Add Now',
                    onTap: () {
                      if (nameCtrl.text.isNotEmpty && ageCtrl.text.isNotEmpty) {
                        setState(() {
                          (_passengers[passengerIndex]['nameController']
                                      as TextEditingController)
                                  .text =
                              nameCtrl.text;
                          (_passengers[passengerIndex]['ageController']
                                      as TextEditingController)
                                  .text =
                              ageCtrl.text;
                          _passengers[passengerIndex]['gender'] =
                              selectedGender;
                        });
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

  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.busData['totalPrice'] ?? 391;
    final selectedSeats =
        (widget.busData['selectedSeats'] as List?)?.cast<int>() ?? [3, 4];
    final seatLabel =
        'Seat No.${selectedSeats.map((s) => s.toString().padLeft(2, '0')).join(',')}';

    return BlocListener<PassengerCubit, PassengerState>(
      listener: (context, state) {
        if (state is PassengerValidated) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PaymentOptions()),
          );
        } else if (state is PassengerError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBarWithBack(
          title: widget.busData['name'] ?? 'Shamoli Travels',
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Route info card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.greyBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Visakhapatnam to Bangalore',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'May 25th 2024, 10:00AM-06:00PM',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.directions_bus,
                      color: AppColors.grey,
                      size: 28,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Contact Info
              const Text('Contact Info', style: AppTextStyles.heading3),
              const SizedBox(height: 10),
              AppInputField(
                hint: 'Email ID',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.greyBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: InputDecoration(
                    hintText: 'Mobile Number',
                    hintStyle: AppTextStyles.labelGrey,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Passenger Info header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Passenger Information',
                    style: AppTextStyles.heading3,
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: const Row(
                      children: [
                        Icon(
                          Icons.people_alt_outlined,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Add Travelers List',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Passengers list
              ...List.generate(_passengers.length, (index) {
                final p = _passengers[index];
                final nameCtrl = p['nameController'] as TextEditingController;
                final ageCtrl = p['ageController'] as TextEditingController;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.airline_seat_recline_normal,
                          size: 20,
                          color: AppColors.grey,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Passenger Details\n${p['seat']}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AppInputField(hint: 'Name', controller: nameCtrl),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: AppInputField(
                            hint: 'Age',
                            controller: ageCtrl,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        _GenderToggle(
                          selected: p['gender'],
                          onChanged: (val) => setState(() => p['gender'] = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // "Add From Saved List" → opens add_passenger bottom sheet
                    OutlinedButton.icon(
                      onPressed: () => _showAddPassengerSheet(context, index),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add From Saved List'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textDark,
                        side: const BorderSide(color: AppColors.divider),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              }),

              // Coupons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Coupons for you only',
                    style: AppTextStyles.heading3,
                  ),
                  GestureDetector(
                    onTap: () => _showCouponsSheet(context),
                    child: const Text(
                      'See All Coupons',
                      style: TextStyle(color: AppColors.accent, fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (_appliedCoupon != null) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primaryDark),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _appliedCoupon!['code']!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _appliedCoupon!['title']!,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              _appliedCoupon!['description']!,
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _appliedCoupon = null),
                        child: const Text(
                          'Remove',
                          style: TextStyle(color: AppColors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(
                height: 80,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 2,
                  itemBuilder: (_, i) => Container(
                    width: 200,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: i == 0 ? Colors.green : Colors.amber,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: i == 0 ? Colors.green : Colors.amber,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            '25%\nOFF',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Lorem ipsum dolor sit amet consectetur',
                                style: TextStyle(fontSize: 11),
                              ),
                              GestureDetector(
                                onTap: () => setState(
                                  () => _appliedCoupon = {
                                    'code': i == 0 ? 'SAVE25' : 'FLAT50',
                                    'title': i == 0
                                        ? '25% OFF applied'
                                        : 'Flat Rs.50 OFF applied',
                                    'description': i == 0
                                        ? 'You saved 25% on this booking'
                                        : 'You saved Rs.50 on this booking',
                                  },
                                ),
                                child: Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'Apply',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Billing Details
              const Text('Billing Details', style: AppTextStyles.heading3),
              const SizedBox(height: 10),
              _BillingRow('Basic Billing', '₹344'),
              _BillingRow('GST', '₹24.4'),
              _BillingRow('Other Taxes', '₹12.6'),
              const AppDivider(),
              _BillingRow('Total Bill', '₹$totalPrice', isBold: true),
              const SizedBox(height: 80),
            ],
          ),
        ),

        // Bottom bar
        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: AppColors.white,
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
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(seatLabel, style: AppTextStyles.bodySmall),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: AppPrimaryButton(
                    text: 'Proceed Now',
                    onTap: () {
                      context.read<PassengerCubit>().validateAndProceed(
                        email: _emailController.text,
                        mobile: _mobileController.text,
                        passengers: _passengers,
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCouponsSheet(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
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
              const Text('Available Coupons', style: AppTextStyles.heading3),
              const SizedBox(height: 16),
              ...List.generate(5, (index) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.primaryDark.withValues(alpha: 0.3),
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'GET20',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Coupon $index',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Get 20% off up to ₹100',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _appliedCoupon = {
                              'code': 'GET20',
                              'title': '20% OFF applied',
                              'description':
                                  'You saved up to Rs.100 on this booking',
                            };
                          });
                          Navigator.pop(ctx);
                        },
                        child: const Text(
                          'Apply',
                          style: TextStyle(color: AppColors.accent),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

// ─── Helpers ─────────────────────────────────────────────────
class _GenderToggle extends StatelessWidget {
  final String selected;
  final Function(String) onChanged;
  const _GenderToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: ['Male', 'Female'].map((g) {
        final isSelected = g == selected;
        return GestureDetector(
          onTap: () => onChanged(g),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            margin: const EdgeInsets.only(left: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? (g == 'Male' ? Colors.blue.shade100 : Colors.pink.shade100)
                  : AppColors.greyBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person,
                  size: 14,
                  color: isSelected
                      ? (g == 'Male' ? Colors.blue : Colors.pink)
                      : AppColors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  g,
                  style: TextStyle(
                    color: isSelected
                        ? (g == 'Male' ? Colors.blue : Colors.pink)
                        : AppColors.textGrey,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _BillingRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  const _BillingRow(this.label, this.value, {this.isBold = false});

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
