import 'package:flutter/material.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';

class FAQ extends StatefulWidget {
  const FAQ({super.key});

  @override
  State<FAQ> createState() => _FAQState();
}

class _FAQState extends State<FAQ> {
  int? _openIndex;

  static const List<Map<String, String>> _faqs = [
    {
      'q': 'How do I book a bus ticket?',
      'a':
          'Enter your from and to locations, choose a travel date, select a bus, pick seats, and complete payment.',
    },
    {
      'q': 'Can I change my pickup point?',
      'a':
          'Pickup point changes depend on operator rules and availability before departure.',
    },
    {
      'q': 'Where can I see my ticket?',
      'a':
          'Open My Bookings and tap the active booking to view ticket details.',
    },
    {
      'q': 'How do cancellations work?',
      'a':
          'Cancellation charges depend on the time left before departure and the bus operator policy.',
    },
    {
      'q': 'When will I receive my refund?',
      'a':
          'Eligible refunds are usually processed within 4-5 business days after cancellation.',
    },
    {
      'q': 'Can I book multiple seats?',
      'a':
          'Yes, you can select multiple available seats before proceeding to passenger details.',
    },
    {
      'q': 'What if payment fails?',
      'a':
          'If payment fails but money is deducted, the amount is normally reversed by your bank or payment provider.',
    },
    {
      'q': 'How do I contact support?',
      'a':
          'Use the Help tab or support icon to call or email the WeeBus support team.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarWithBack(title: 'FAQ', leadingLeftMargin: 20),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _faqs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = _faqs[index];
          final isOpen = _openIndex == index;
          return Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isOpen ? AppColors.primaryDark : AppColors.cardBorder,
              ),
            ),
            child: Column(
              children: [
                ListTile(
                  onTap: () {
                    setState(() => _openIndex = isOpen ? null : index);
                  },
                  title: Text(
                    item['q']!,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: Icon(
                    isOpen
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: isOpen ? AppColors.primaryDark : AppColors.grey,
                  ),
                ),
                if (isOpen)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        item['a']!,
                        style: AppTextStyles.bodySmall.copyWith(height: 1.45),
                      ),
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
