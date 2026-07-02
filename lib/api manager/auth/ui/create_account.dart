import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_routes.dart';
import '../../../../utility/fields/app_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../bloc/auth_bloc.dart';
import '../../../navbar/my account/ui/terms_conditions.dart';

class CreateAccount extends StatefulWidget {
  final String? verifiedMobile;

  const CreateAccount({super.key, this.verifiedMobile});

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  String _selectedGender = 'Male';
  bool _acceptTerms = false;
  bool get _canSubmit =>
      _acceptTerms &&
      _nameController.text.trim().isNotEmpty &&
      _mobileController.text.length == 10 &&
      _emailController.text.trim().isNotEmpty;

  final List<String> _genders = ['Male', 'Female', 'Other'];

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.verifiedMobile != null) {
      _mobileController.text = widget.verifiedMobile!;
    }
    _nameController.addListener(() => setState(() {}));
    _mobileController.addListener(() => setState(() {}));
    _emailController.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AccountCreatedSuccess) {
          import_shared_prefs() async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool('isLoggedIn', true);
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.navbar,
              (_) => false,
            );
          }

          import_shared_prefs();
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
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  const Text('Update Profile!', style: AppTextStyles.heading2),
                  const SizedBox(height: 8),
                  Text(
                    'Update Profile so that you Can\nBook the Tickets Here!',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 36),

                  AppInputField(hint: 'Name', controller: _nameController),
                  const SizedBox(height: 16),

                  _PhoneNumberField(
                    controller: _mobileController,
                    enabled: widget.verifiedMobile == null,
                  ),
                  const SizedBox(height: 16),

                  AppInputField(
                    hint: 'Email ID',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),

                  // Gender Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.greyBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButton<String>(
                      value: _selectedGender,
                      isExpanded: true,
                      underline: const SizedBox(),
                      hint: const Text('Gender'),
                      items: _genders
                          .map(
                            (g) => DropdownMenuItem(value: g, child: Text(g)),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedGender = val);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Terms checkbox
                  Row(
                    children: [
                      Checkbox(
                        value: _acceptTerms,
                        onChanged: (val) =>
                            setState(() => _acceptTerms = val ?? false),
                        activeColor: AppColors.primaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            children: [
                              const TextSpan(
                                text: 'I Accept all ',
                                style: TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 14,
                                ),
                              ),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.baseline,
                                baseline: TextBaseline.alphabetic,
                                child: GestureDetector(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const TermsConditions(),
                                    ),
                                  ),
                                  child: const Text(
                                    'Terms & Conditions',
                                    style: TextStyle(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Opacity(
                    opacity: _canSubmit ? 1 : 0.45,
                    child: AppPrimaryButton(
                      text: 'SUBMIT',
                      onTap: (state is AuthLoading || !_canSubmit)
                          ? () {}
                          : () {
                              context.read<AuthBloc>().add(
                                CreateAccountEvent(
                                  name: _nameController.text,
                                  mobile: _mobileController.text,
                                  email: _emailController.text,
                                  gender: _selectedGender,
                                ),
                              );
                            },
                    ),
                  ),

                  if (state is AuthLoading)
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: CircularProgressIndicator(),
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
}

class _PhoneNumberField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;

  const _PhoneNumberField({required this.controller, this.enabled = true});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.greyBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        enabled: enabled,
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
