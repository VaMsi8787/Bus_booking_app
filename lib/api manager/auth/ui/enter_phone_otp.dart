import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import '../bloc/auth_bloc.dart';
import 'otp_verification.dart';

class EnterPhoneNumber extends StatefulWidget {
  const EnterPhoneNumber({super.key});

  @override
  State<EnterPhoneNumber> createState() => _EnterPhoneNumberState();
}

class _EnterPhoneNumberState extends State<EnterPhoneNumber> {
  final TextEditingController _phoneController = TextEditingController();
  bool get _isPhoneValid => _phoneController.text.length == 10;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() {
      if (_phoneController.text.length == 10) {
        FocusScope.of(context).unfocus();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is OtpSentSuccess) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: context.read<AuthBloc>(),
                  child: OtpVerification(phoneNumber: state.phoneNumber),
                ),
              ),
            );
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.white,
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                children: [
                  // Top illustration
                  SizedBox(
                    height: 310,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: SizedBox(
                      width: double.infinity,
                        child: Image.asset(
                            'assets/images/create_account.png',
                            fit: BoxFit.fitWidth,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 140,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryDark,
                                    borderRadius: BorderRadius.circular(12),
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
                      ),
                    ),
                  ),

                  // Bottom content
                  Padding(
                      padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            "Time's Ticking! Catch the Wee Bus\nNow for Instant Departures!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Please Login With your Mobile Number so that you\ncan start your Bookings',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyLarge.copyWith(
                              height: 1.4,
                              color: AppColors.textGrey,
                            ),
                          ),
                          const SizedBox(height: 34),
                          _PhoneNumberField(controller: _phoneController),
                          const SizedBox(height: 28),
                          Opacity(
                            opacity: _isPhoneValid ? 1 : 0.45,
                            child: AppPrimaryButton(
                              text: 'GET OTP',
                              onTap: state is AuthLoading || !_isPhoneValid
                                  ? () {}
                                  : () {
                                      context.read<AuthBloc>().add(
                                        SendOtpEvent(_phoneController.text),
                                      );
                                    },
                            ),
                          ),
                          if (state is AuthLoading)
                            const Padding(
                              padding: EdgeInsets.only(top: 16),
                              child: Center(child: CircularProgressIndicator()),
                            ),
                        ],
                      ),
                  ),
                ],
              ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PhoneNumberField extends StatelessWidget {
  final TextEditingController controller;

  const _PhoneNumberField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.greyBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(10),
        ],
        decoration: InputDecoration(
          hintText: 'Mobile Number',
          hintStyle: AppTextStyles.labelGrey,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text('\u{1F1EE}\u{1F1F3}', style: TextStyle(fontSize: 18)),
                SizedBox(width: 8),
                Text(
                  '+91',
                  style: TextStyle(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 8),
                SizedBox(
                  height: 24,
                  child: VerticalDivider(width: 1, color: AppColors.divider),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
