import 'package:flutter/material.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';

class PrivacyPolicy extends StatelessWidget {
  const PrivacyPolicy({super.key});

  static const List<Map<String, Object>> _sections = [
    {
      'icon': Icons.person_outline,
      'title': 'Profile and Contact Data',
      'body':
          'We use your name, mobile number, gender, and profile details to create bookings, send ticket alerts, and identify your account during support.',
    },
    {
      'icon': Icons.route_outlined,
      'title': 'Route and Seat Details',
      'body':
          'Your selected route, travel date, pickup point, dropping point, bus operator, passenger details, and seat numbers are stored for ticket management.',
    },
    {
      'icon': Icons.payments_outlined,
      'title': 'Payments and Refunds',
      'body':
          'We record payment status, order IDs, refund status, and billing amounts. Sensitive card, UPI, or bank credentials are handled by payment partners.',
    },
    {
      'icon': Icons.notifications_outlined,
      'title': 'Trip Notifications',
      'body':
          'We send booking confirmations, bus arrival alerts, cancellation updates, refund updates, offers, and review reminders.',
    },
    {
      'icon': Icons.support_agent,
      'title': 'Support Conversations',
      'body':
          'Calls, emails, issue descriptions, and booking references may be used to resolve ticket, refund, route, or operator-related requests.',
    },
    {
      'icon': Icons.handshake_outlined,
      'title': 'Sharing With Operators',
      'body':
          'Only required booking information is shared with bus operators, boarding staff, payment partners, and service providers.',
    },
    {
      'icon': Icons.lock_outline,
      'title': 'Security',
      'body':
          'We use reasonable safeguards to protect booking data and restrict access to operational teams who need it.',
    },
    {
      'icon': Icons.manage_accounts_outlined,
      'title': 'Your Controls',
      'body':
          'You can update your profile, request account deletion, or contact support for questions about your stored booking information.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarWithBack(
        title: 'Privacy Policy',
        leadingLeftMargin: 20,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _IntroCard(
            title: 'How WeeBus Handles Your Data',
            body:
                'This policy explains how your bus booking, route, payment, refund, and support information is used inside the app.',
          ),
          const SizedBox(height: 12),
          ..._sections.map((section) => _PolicyCard(section: section)),
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  final String title;
  final String body;

  const _IntroCard({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: AppTextStyles.bodySmall.copyWith(
              color: Colors.white70,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyCard extends StatelessWidget {
  final Map<String, Object> section;

  const _PolicyCard({required this.section});

  @override
  Widget build(BuildContext context) {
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
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryDark.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              section['icon'] as IconData,
              color: AppColors.primaryDark,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section['title'] as String,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  section['body'] as String,
                  style: AppTextStyles.bodySmall.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
