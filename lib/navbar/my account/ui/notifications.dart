import 'package:flutter/material.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';

class Notifications extends StatelessWidget {
  const Notifications({super.key});

  static const List<Map<String, String>> _notifications = [
    {
      'title': 'Booking Confirmed',
      'message': 'Your WeeBus ticket to Bangalore has been confirmed.',
      'time': 'Today, 10:30 AM',
    },
    {
      'title': 'Bus Arriving Soon',
      'message':
          'Your bus will reach Visakhapatnam pickup point in 20 minutes.',
      'time': 'Today, 09:45 AM',
    },
    {
      'title': 'Payment Successful',
      'message': 'We received your payment of Rs. 391 successfully.',
      'time': 'Yesterday, 07:20 PM',
    },
    {
      'title': 'Refund Processed',
      'message': 'Your cancelled ticket refund has been processed.',
      'time': 'Yesterday, 04:10 PM',
    },
    {
      'title': 'New Offer Available',
      'message': 'Get special fares on selected weekend bus routes.',
      'time': '26 Jun, 11:15 AM',
    },
    {
      'title': 'Trip Completed',
      'message': 'Hope you had a comfortable journey with WeeBus.',
      'time': '25 Jun, 08:30 PM',
    },
    {
      'title': 'Review Your Trip',
      'message':
          'Share your rating and help us improve your travel experience.',
      'time': '25 Jun, 08:45 PM',
    },
    {
      'title': 'Pickup Point Updated',
      'message': 'Your pickup point has been updated to Dwaraka Nagar.',
      'time': '24 Jun, 06:05 PM',
    },
  ];

  static const List<IconData> _icons = [
    Icons.confirmation_number_outlined,
    Icons.directions_bus_outlined,
    Icons.payments_outlined,
    Icons.currency_rupee,
    Icons.local_offer_outlined,
    Icons.check_circle_outline,
    Icons.star_border,
    Icons.location_on_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarWithBack(
        title: 'Notifications',
        leadingLeftMargin: 20,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _notifications.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = _notifications[index];
          final icon = _icons[index % _icons.length];
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.primaryDark, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title']!,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(item['message']!, style: AppTextStyles.bodySmall),
                      const SizedBox(height: 6),
                      Text(
                        item['time']!,
                        style: const TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
