import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/fields/app_widgets.dart';

// ─── Cubit ───────────────────────────────────────────────────
abstract class EditProfileState {}

class EditProfileInitial extends EditProfileState {}

class EditProfileLoading extends EditProfileState {}

class EditProfileSuccess extends EditProfileState {}

class EditProfileError extends EditProfileState {
  final String message;
  EditProfileError(this.message);
}

class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit() : super(EditProfileInitial());

  void updateProfile({
    required String name,
    required String phone,
    required String email,
    required String gender,
  }) {
    if (name.isEmpty || phone.isEmpty || email.isEmpty) {
      emit(EditProfileError('Please fill all required fields'));
      return;
    }
    emit(EditProfileLoading());
    Future.delayed(const Duration(milliseconds: 800), () {
      emit(EditProfileSuccess());
    });
  }
}

// ─── UI ──────────────────────────────────────────────────────
class EditProfile extends StatelessWidget {
  const EditProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditProfileCubit(),
      child: const _EditProfileBody(),
    );
  }
}

class _EditProfileBody extends StatefulWidget {
  const _EditProfileBody();

  @override
  State<_EditProfileBody> createState() => _EditProfileBodyState();
}

class _EditProfileBodyState extends State<_EditProfileBody> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedGender;

  final List<String> _genders = ['Male', 'Female', 'Other'];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EditProfileCubit, EditProfileState>(
      listener: (context, state) {
        if (state is EditProfileSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully!')),
          );
          Navigator.pop(context);
        } else if (state is EditProfileError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBarWithBack(
            title: 'Manage Profile',
            leadingLeftMargin: 20,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              children: [
                // Name
                AppInputField(hint: 'Name', controller: _nameController),
                const SizedBox(height: 14),

                // Phone
                AppInputField(
                  hint: 'Mobile Number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),

                // Email
                AppInputField(
                  hint: 'Email ID',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),

                // Gender dropdown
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
                    hint: const Text('Enter Gender'),
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: _genders
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedGender = val);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 32),

                // Update button
                AppPrimaryButton(
                  text: 'UPDATE PROFILE',
                  onTap: state is EditProfileLoading
                      ? () {}
                      : () {
                          context.read<EditProfileCubit>().updateProfile(
                            name: _nameController.text,
                            phone: _phoneController.text,
                            email: _emailController.text,
                            gender: _selectedGender ?? '',
                          );
                        },
                ),

                if (state is EditProfileLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
