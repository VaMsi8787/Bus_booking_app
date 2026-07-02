import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';

// ─── Cubit ───────────────────────────────────────────────────
abstract class HelpState {}

class HelpInitial extends HelpState {}

class HelpLoaded extends HelpState {}

class HelpCallLaunched extends HelpState {}

class HelpMailLaunched extends HelpState {}

class HelpCubit extends Cubit<HelpState> {
  HelpCubit() : super(HelpInitial());

  void load() => emit(HelpLoaded());

  void callUs() => emit(HelpCallLaunched());

  void mailUs() => emit(HelpMailLaunched());
}

// ─── UI ──────────────────────────────────────────────────────
class HelpContactus extends StatelessWidget {
  const HelpContactus({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HelpCubit()..load(),
      child: const _HelpBody(),
    );
  }
}

class _HelpBody extends StatelessWidget {
  const _HelpBody();

  @override
  Widget build(BuildContext context) {
    return BlocListener<HelpCubit, HelpState>(
      listener: (context, state) {
        if (state is HelpCallLaunched) {
          _showContactSheet(
            context: context,
            icon: Icons.phone,
            title: 'Call Us',
            value: '+91 98765 43210',
            launchUri: Uri(scheme: 'tel', path: '+919876543210'),
            description:
                'Our support team is available to help with booking, payment, and trip questions.',
          );
        } else if (state is HelpMailLaunched) {
          _showContactSheet(
            context: context,
            icon: Icons.mail_outline,
            title: 'Mail Us',
            value: 'support@weebus.com',
            launchUri: Uri(
              scheme: 'mailto',
              path: 'support@weebus.com',
              queryParameters: {'subject': 'Wee Bus Support'},
            ),
            description:
                'Send your issue details and booking reference. We will get back to you shortly.',
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top label
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(
                  'Request Help',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Hero illustration
              Container(
                height: 260,
                width: double.infinity,
                color: const Color(0xFFD6EAF8),
                child: Stack(
                  children: [
                    // City background
                    Positioned(
                      right: 0,
                      top: 30,
                      child: Icon(
                        Icons.location_city,
                        size: 160,
                        color: Colors.blue.shade100,
                      ),
                    ),
                    // Bus stop pole & sign
                    Positioned(
                      left: 30,
                      bottom: 0,
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.amber.shade100,
                              border: Border.all(color: Colors.amber, width: 2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.directions_bus,
                                color: Colors.blue.shade700,
                                size: 28,
                              ),
                            ),
                          ),
                          Container(
                            width: 4,
                            height: 60,
                            color: Colors.grey.shade600,
                          ),
                        ],
                      ),
                    ),
                    // People running
                    Positioned(
                      left: 100,
                      bottom: 0,
                      child: Row(
                        children: [
                          Icon(
                            Icons.directions_run,
                            size: 70,
                            color: Colors.orange.shade700,
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.directions_run,
                            size: 60,
                            color: Colors.brown.shade400,
                          ),
                        ],
                      ),
                    ),
                    // Red bus
                    Positioned(
                      right: 16,
                      bottom: 0,
                      child: Container(
                        width: 130,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.red.shade600,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.directions_bus,
                            color: Colors.white,
                            size: 60,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 24),
                      RichText(
                        textAlign: TextAlign.center,
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'How can we Help you!\nHere With ',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            TextSpan(
                              text: 'Wee Bus',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall.copyWith(height: 1.5),
                      ),
                      const SizedBox(height: 28),

                      // Call Us & Mail Us cards
                      Row(
                        children: [
                          // Call Us
                          Expanded(
                            child: GestureDetector(
                              onTap: () => context.read<HelpCubit>().callUs(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.cardBorder,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Stack(
                                      alignment: Alignment.topRight,
                                      children: [
                                        const Icon(
                                          Icons.phone,
                                          size: 48,
                                          color: Colors.blue,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.green,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.circle,
                                                color: Colors.white,
                                                size: 5,
                                              ),
                                              Icon(
                                                Icons.circle,
                                                color: Colors.white,
                                                size: 5,
                                              ),
                                              Icon(
                                                Icons.circle,
                                                color: Colors.white,
                                                size: 5,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Call Us',
                                      style: AppTextStyles.bodyLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),

                          // Mail Us
                          Expanded(
                            child: GestureDetector(
                              onTap: () => context.read<HelpCubit>().mailUs(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.cardBorder,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.05,
                                      ),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Stack(
                                      alignment: Alignment.topRight,
                                      children: [
                                        Icon(
                                          Icons.mail_outline,
                                          size: 48,
                                          color: Colors.purple.shade200,
                                        ),
                                        Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(
                                            color: Colors.green,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Mail Us',
                                      style: AppTextStyles.bodyLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showContactSheet({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required Uri launchUri,
    required String description,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: AppColors.primaryDark.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primaryDark, size: 34),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _launchContact(context, launchUri),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchContact(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Unable to open this contact option.')),
      );
    }
  }
}
