import 'package:flutter/material.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';

class TermsConditions extends StatelessWidget {
  const TermsConditions({super.key});

  static const List<Map<String, Object>> _terms = [
    {
      'icon': Icons.search_outlined,
      'title': 'Search and Availability',
      'body':
          'Bus timings, fares, seat availability, pickup points, and amenities may change until the booking is confirmed.',
    },
    {
      'icon': Icons.confirmation_number_outlined,
      'title': 'Ticket Confirmation',
      'body':
          'A ticket is valid only after successful payment and confirmation. Please check route, date, passenger details, and seat numbers before travelling.',
    },
    {
      'icon': Icons.location_on_outlined,
      'title': 'Boarding and Dropping Points',
      'body':
          'Passengers must reach the selected pickup point before departure. Late arrival may be treated as a no-show by the operator.',
    },
    {
      'icon': Icons.badge_outlined,
      'title': 'Passenger Details',
      'body':
          'Passenger name, age, gender, mobile number, and ID information should be accurate and may be verified during boarding.',
    },
    {
      'icon': Icons.event_busy_outlined,
      'title': 'Cancellation Rules',
      'body':
          'Cancellation charges depend on operator policy and time left before departure. Some late cancellations may not be refundable.',
    },
    {
      'icon': Icons.currency_rupee,
      'title': 'Refund Processing',
      'body':
          'Eligible refunds are returned to the original payment method after deductions. Bank or payment gateway timelines may apply.',
    },
    {
      'icon': Icons.directions_bus_outlined,
      'title': 'Operator Changes',
      'body':
          'The operator may change bus type, boarding point, timing, or amenities due to traffic, breakdowns, or operational reasons.',
    },
    {
      'icon': Icons.support_agent,
      'title': 'Support and Disputes',
      'body':
          'For ticket, payment, cancellation, refund, or journey issues, contact WeeBus support with your booking reference.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarWithBack(
        title: 'Terms and Conditions',
        leadingLeftMargin: 20,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.description_outlined,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Please read these terms before booking, cancelling, or travelling with WeeBus.',
                    style: AppTextStyles.bodyMedium.copyWith(height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(_terms.length, (index) {
            final item = _terms[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Icon(
                        item['icon'] as IconData,
                        color: AppColors.primaryDark,
                        size: 20,
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index + 1}. ${item['title']}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item['body'] as String,
                          style: AppTextStyles.bodySmall.copyWith(height: 1.45),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
