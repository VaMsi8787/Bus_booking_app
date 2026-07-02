import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_routes.dart';
import '../../my booking/ui/my_bookings.dart';
import 'edit_profile.dart';
import 'notifications.dart';
import 'about_us.dart';
import 'terms_conditions.dart';
import 'privacy_policy.dart';
import 'faq.dart';

// ─── Cubit ───────────────────────────────────────────────────
abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final String name;
  final String phone;
  final String initials;
  ProfileLoaded({
    required this.name,
    required this.phone,
    required this.initials,
  });
}

class ProfileLoggedOut extends ProfileState {}

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  void loadProfile() {
    emit(ProfileLoading());
    Future.delayed(const Duration(milliseconds: 400), () {
      emit(ProfileLoaded(name: 'Jonny', phone: '6663629999', initials: ''));
    });
  }

  void logout() {
    emit(ProfileLoggedOut());
  }
}

// ─── UI ──────────────────────────────────────────────────────
class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit()..loadProfile(),
      child: const _ProfileBody(),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoggedOut) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.getStarted,
            (_) => false,
          );
        }
      },
      builder: (context, state) {
        if (state is ProfileLoading || state is ProfileInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final profile = state is ProfileLoaded ? state : null;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Avatar + Name section
                  Container(
                    width: double.infinity,
                    color: AppColors.background,
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.primaryDark.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person,
                            color: AppColors.primaryDark,
                            size: 44,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          profile?.name ?? 'Jonny',
                          style: AppTextStyles.heading3,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          profile?.phone ?? '6663629999',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Top section: My Profile + My Bookings
                  _MenuCard(
                    items: [
                      _MenuItem(
                        icon: Icons.person_outline,
                        label: 'My Profile',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EditProfile(),
                          ),
                        ),
                      ),
                      _MenuItem(
                        icon: Icons.confirmation_number_outlined,
                        label: 'My Bookings',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const MyBookings()),
                        ),
                        showDivider: false,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Bottom section
                  _MenuCard(
                    items: [
                      _MenuItem(
                        icon: Icons.notifications_outlined,
                        label: 'Notifications',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const Notifications(),
                          ),
                        ),
                      ),
                      _MenuItem(
                        icon: Icons.info_outline,
                        label: 'About Us',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AboutUs()),
                        ),
                      ),
                      _MenuItem(
                        icon: Icons.description_outlined,
                        label: 'Terms and Conditions',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TermsConditions(),
                          ),
                        ),
                      ),
                      _MenuItem(
                        icon: Icons.privacy_tip_outlined,
                        label: 'Privacy Policy',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PrivacyPolicy(),
                          ),
                        ),
                      ),
                      _MenuItem(
                        icon: Icons.help_outline,
                        label: 'FAQ',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const FAQ()),
                        ),
                      ),
                      _MenuItem(
                        icon: Icons.logout,
                        label: 'Logout',
                        onTap: () => _showLogoutSheet(context),
                      ),
                      _MenuItem(
                        icon: Icons.delete_outline,
                        label: 'Delete Account',
                        onTap: () => _showDeleteAccountSheet(context),
                        showDivider: false,
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showLogoutSheet(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ConfirmBottomSheet(
        icon: Icons.logout_rounded,
        iconColor: AppColors.primaryDark,
        iconBg: AppColors.primaryDark.withValues(alpha: 0.08),
        title: 'Logout',
        description:
            'Are you sure you want to logout? You will need to sign in again to access your account.',
        confirmLabel: 'Yes, Logout',
        confirmColor: AppColors.primaryDark,
        onConfirm: () {
          Navigator.pop(context);
          cubit.logout();
        },
      ),
    );
  }

  void _showDeleteAccountSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ConfirmBottomSheet(
        icon: Icons.delete_forever_rounded,
        iconColor: AppColors.red,
        iconBg: AppColors.red.withValues(alpha: 0.08),
        title: 'Delete Account',
        description:
            'This action is permanent and cannot be undone. All your bookings, history, and personal data will be erased.',
        confirmLabel: 'Yes, Delete Account',
        confirmColor: AppColors.red,
        onConfirm: () {
          Navigator.pop(context);
          // TODO: call delete account API then logout
          context.read<ProfileCubit>().logout();
        },
      ),
    );
  }
}

// ─── Confirm Bottom Sheet ─────────────────────────────────────
class _ConfirmBottomSheet extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String description;
  final String confirmLabel;
  final Color confirmColor;
  final VoidCallback onConfirm;

  const _ConfirmBottomSheet({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.description,
    required this.confirmLabel,
    required this.confirmColor,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Icon circle
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 36),
          ),
          const SizedBox(height: 20),
          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          // Description
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textGrey,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          // Confirm button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: confirmColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                confirmLabel,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Cancel button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppColors.divider),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers ─────────────────────────────────────────────────
class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((e) => e.value).toList(),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showDivider;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: AppColors.primaryDark, size: 22),
          title: Text(label, style: AppTextStyles.bodyMedium),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: AppColors.grey,
          ),
          onTap: onTap,
        ),
        if (showDivider)
          const Divider(
            height: 1,
            indent: 54,
            endIndent: 16,
            color: AppColors.divider,
          ),
      ],
    );
  }
}
