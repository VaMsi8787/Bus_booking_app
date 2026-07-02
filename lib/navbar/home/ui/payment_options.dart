import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_routes.dart';
import '../../../../utility/fields/app_widgets.dart';

// ─── Payment Cubit ────────────────────────────────────────────
abstract class PaymentState {}

class PaymentInitial extends PaymentState {}

class PaymentProcessing extends PaymentState {}

class PaymentSuccess extends PaymentState {}

class PaymentError extends PaymentState {
  final String message;
  PaymentError(this.message);
}

class PaymentCubit extends Cubit<PaymentState> {
  PaymentCubit() : super(PaymentInitial());

  void processPayment(String method) {
    emit(PaymentProcessing());
    Future.delayed(const Duration(seconds: 2), () {
      emit(PaymentSuccess());
    });
  }
}

// ─── Payment Options UI ───────────────────────────────────────
class PaymentOptions extends StatelessWidget {
  const PaymentOptions({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PaymentCubit(),
      child: const _PaymentOptionsBody(),
    );
  }
}

class _PaymentOptionsBody extends StatelessWidget {
  const _PaymentOptionsBody();

  @override
  Widget build(BuildContext context) {
    return BlocListener<PaymentCubit, PaymentState>(
      listener: (context, state) {
        if (state is PaymentSuccess) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const BookingSuccessful()),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: AppBarWithBack(),
        body: Column(
          children: [
            // Razorpay Header
            Container(
              padding: const EdgeInsets.all(16),
              color: const Color(0xFF3B5BDB),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'A',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3B5BDB),
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Acme Corp',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Row(
                          children: [
                            Icon(Icons.verified, color: Colors.green, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Razorpay Trusted Business',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'Cards, UPI & More',
                      style: AppTextStyles.heading3,
                    ),
                    const SizedBox(height: 16),

                    // Card
                    _PaymentOption(
                      icon: Icons.credit_card,
                      title: 'Card',
                      subtitle: 'VISA  Mastercard  RuPay  Diners  ⬤ & more',
                      onTap: () =>
                          context.read<PaymentCubit>().processPayment('Card'),
                    ),
                    const AppDivider(),

                    // UPI
                    _PaymentOption(
                      icon: Icons.qr_code,
                      title: 'UPI / QR',
                      subtitle: 'GPay  PhonePe  Paytm  & more',
                      onTap: () =>
                          context.read<PaymentCubit>().processPayment('UPI'),
                    ),
                    const AppDivider(),

                    // Netbanking
                    _PaymentOption(
                      icon: Icons.account_balance,
                      title: 'Netbanking',
                      subtitle: 'All Indian banks',
                      onTap: () => context.read<PaymentCubit>().processPayment(
                        'Netbanking',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Bottom bar
        bottomNavigationBar: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: AppColors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '₹391',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text('Seat No.03,04', style: AppTextStyles.bodySmall),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: BlocBuilder<PaymentCubit, PaymentState>(
                    builder: (context, state) {
                      return AppPrimaryButton(
                        text: state is PaymentProcessing
                            ? 'Processing...'
                            : 'Proceed Now',
                        onTap: state is PaymentProcessing
                            ? () {}
                            : () => context.read<PaymentCubit>().processPayment(
                                'UPI',
                              ),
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
}

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primaryDark, size: 28),
      title: Text(title, style: AppTextStyles.bodyLarge),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColors.grey,
      ),
      onTap: onTap,
    );
  }
}

// ─── Booking Successful UI ────────────────────────────────────
class BookingSuccessful extends StatelessWidget {
  const BookingSuccessful({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const Spacer(),
              // Success icon
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.green,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 44),
              ),
              const SizedBox(height: 20),
              const Text('Booking Successful!', style: AppTextStyles.heading2),
              const SizedBox(height: 8),
              Text(
                'You have completed your\nPayment Successfully',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(height: 1.5),
              ),
              const SizedBox(height: 32),

              // Bus illustration
              SizedBox(
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // city bg
                    Positioned(
                      bottom: 0,
                      child: Icon(
                        Icons.location_city,
                        size: 100,
                        color: AppColors.greyLight,
                      ),
                    ),
                    Icon(
                      Icons.directions_bus,
                      size: 90,
                      color: AppColors.lightBlue,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Journey info
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('10:00', style: AppTextStyles.timeLarge),
                        const Text(
                          'Visakhapatnam',
                          style: AppTextStyles.bodySmall,
                        ),
                        Text('12 May 2024', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      const Icon(
                        Icons.circle,
                        color: AppColors.green,
                        size: 10,
                      ),
                      Container(width: 60, height: 1, color: AppColors.divider),
                    ],
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    '06 Hrs',
                    style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      const Icon(Icons.circle, color: Colors.blue, size: 10),
                      Container(width: 60, height: 1, color: AppColors.divider),
                    ],
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('14:00', style: AppTextStyles.timeLarge),
                        const Text('Bangalore', style: AppTextStyles.bodySmall),
                        Text('12 May 2024', style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),

              // Bottom buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        AppRoutes.navbar,
                        (_) => false,
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(color: AppColors.divider),
                      ),
                      child: const Text(
                        'Explore More',
                        style: TextStyle(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppPrimaryButton(
                      text: 'Download Ticket',
                      onTap: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
