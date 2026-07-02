import 'package:flutter/material.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';

class AboutUs extends StatelessWidget {
  const AboutUs({super.key});

  static const List<Map<String, String>> _highlights = [
    {
      'title': 'Easy Bus Booking',
      'body':
          'Search routes, compare buses, select seats, and book tickets in a few steps.',
    },
    {
      'title': 'Transparent Details',
      'body':
          'View timings, boarding points, dropping points, fares, and passenger information before checkout.',
    },
    {
      'title': 'Secure Payments',
      'body':
          'Complete bookings with trusted payment flows and clear refund tracking.',
    },
    {
      'title': 'Live Trip Support',
      'body':
          'Use Help to call or email support for booking, cancellation, or refund questions.',
    },
    {
      'title': 'Simple Cancellations',
      'body':
          'Review cancellation policies and track refund progress from your booking details.',
    },
    {
      'title': 'Better Travel Choices',
      'body':
          'Filter buses by type, timing, amenities, pickup point, and price.',
    },
    {
      'title': 'Customer Reviews',
      'body':
          'Rate completed journeys and upload photos to help improve travel quality.',
    },
    {
      'title': 'Built for Daily Travel',
      'body':
          'WeeBus is designed for quick, repeatable booking across familiar routes.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarWithBack(title: 'About Us', leadingLeftMargin: 20),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'WeeBus',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'A simple bus booking experience for finding routes, choosing seats, managing tickets, and getting support when you need it.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white70,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._highlights.map(
            (item) => Container(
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
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.primaryDark,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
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
                        Text(
                          item['body']!,
                          style: AppTextStyles.bodySmall.copyWith(height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
