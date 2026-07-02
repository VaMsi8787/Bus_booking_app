import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart' show ImagePicker;
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_widgets.dart';
import 'added_ratings.dart';

// ─── Cubit ───────────────────────────────────────────────────
abstract class RatingsReviewState {}

class RatingsReviewInitial extends RatingsReviewState {}

class RatingsReviewLoading extends RatingsReviewState {}

class RatingsReviewSubmitted extends RatingsReviewState {}

class RatingsReviewError extends RatingsReviewState {
  final String message;
  RatingsReviewError(this.message);
}

class RatingsReviewCubit extends Cubit<RatingsReviewState> {
  RatingsReviewCubit() : super(RatingsReviewInitial());

  void submitReview({
    required int rating,
    required String feedback,
    required List<String> photoUrls,
  }) {
    if (rating == 0) {
      emit(RatingsReviewError('Please select a rating'));
      return;
    }
    emit(RatingsReviewLoading());
    Future.delayed(const Duration(milliseconds: 800), () {
      emit(RatingsReviewSubmitted());
    });
  }
}

// ─── UI ──────────────────────────────────────────────────────
class RatingsReview extends StatelessWidget {
  const RatingsReview({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RatingsReviewCubit(),
      child: const _RatingsReviewBody(),
    );
  }
}

class _RatingsReviewBody extends StatefulWidget {
  const _RatingsReviewBody();

  @override
  State<_RatingsReviewBody> createState() => _RatingsReviewBodyState();
}

class _RatingsReviewBodyState extends State<_RatingsReviewBody> {
  int _selectedRating = 0;
  final _feedbackController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final List<String> _uploadedPhotos = [];

  Future<void> _pickImages() async {
    final remainingSlots = 4 - _uploadedPhotos.length;
    if (remainingSlots <= 0) {
      _showImageLimitMessage();
      return;
    }

    final selectedImages = await _imagePicker.pickMultiImage();
    if (!mounted || selectedImages.isEmpty) return;

    final imagesToAdd = selectedImages
        .take(remainingSlots)
        .map((image) => image.path)
        .toList();
    setState(() => _uploadedPhotos.addAll(imagesToAdd));

    if (selectedImages.length > remainingSlots) {
      _showImageLimitMessage();
    }
  }

  void _showImageLimitMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('You can upload up to 4 images only')),
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RatingsReviewCubit, RatingsReviewState>(
      listener: (context, state) {
        if (state is RatingsReviewSubmitted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AddedRatings()),
          );
        } else if (state is RatingsReviewError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: AppBarWithBack(
            title: 'Rate Your Journey',
            leadingLeftMargin: 20,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Illustration
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.greyBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Phone with emoji faces
                      Container(
                        width: 120,
                        height: 180,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primaryDark,
                            width: 3,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _EmojiRow(
                              emoji: '😊',
                              isSelected: _selectedRating == 5,
                            ),
                            _EmojiRow(
                              emoji: '😐',
                              isSelected: _selectedRating == 4,
                            ),
                            _EmojiRow(
                              emoji: '😞',
                              isSelected: _selectedRating == 3,
                            ),
                            _EmojiRow(
                              emoji: '😢',
                              isSelected: _selectedRating == 2,
                            ),
                            _EmojiRow(
                              emoji: '😡',
                              isSelected: _selectedRating == 1,
                            ),
                          ],
                        ),
                      ),
                      // Star badge
                      Positioned(
                        top: 16,
                        right: 40,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(color: Colors.black12, blurRadius: 6),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: AppColors.starYellow,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.star,
                                color: AppColors.starYellow,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.star,
                                color: AppColors.starYellow,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.star_border,
                                color: AppColors.grey,
                                size: 14,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Check badge
                      Positioned(
                        top: 30,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.green,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                      // Girl illustration
                      Positioned(
                        right: 16,
                        bottom: 0,
                        child: Icon(
                          Icons.person_2,
                          size: 100,
                          color: AppColors.primaryDark.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                const Text(
                  'How are you Feeling the Journey?',
                  style: AppTextStyles.heading3,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Lorem Ipsum is simply dummy text of the printing and typesetting industry.',
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Star rating selector
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () => setState(() => _selectedRating = index + 1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          index < _selectedRating
                              ? Icons.star
                              : Icons.star_border,
                          color: index < _selectedRating
                              ? AppColors.starYellow
                              : AppColors.grey,
                          size: 36,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),

                // Feedback text box
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.greyBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _feedbackController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Share your Feedback Here',
                      hintStyle: AppTextStyles.labelGrey,
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Upload Photos
                Align(
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    'Upload Photos',
                    style: AppTextStyles.bodyLarge,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: _pickImages,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: AppColors.greyBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: 32,
                          color: AppColors.grey,
                        ),
                        SizedBox(height: 6),
                        Text('Upload Photos', style: AppTextStyles.labelGrey),
                      ],
                    ),
                  ),
                ),

                if (_uploadedPhotos.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 70,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _uploadedPhotos.length,
                      itemBuilder: (_, i) => Container(
                        width: 80,
                        margin: const EdgeInsets.only(right: 8),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(_uploadedPhotos[i]),
                                width: 80,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 80,
                                  height: 70,
                                  decoration: BoxDecoration(
                                    color: AppColors.greyLight,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.photo,
                                    color: AppColors.grey,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: -6,
                              right: -6,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _uploadedPhotos.removeAt(i)),
                                child: Container(
                                  width: 22,
                                  height: 22,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryDark,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                AppPrimaryButton(
                  text: 'Submit Feedback',
                  onTap: state is RatingsReviewLoading
                      ? () {}
                      : () {
                          context.read<RatingsReviewCubit>().submitReview(
                            rating: _selectedRating,
                            feedback: _feedbackController.text,
                            photoUrls: List<String>.from(_uploadedPhotos),
                          );
                        },
                ),
                if (state is RatingsReviewLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: CircularProgressIndicator(),
                  ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmojiRow extends StatelessWidget {
  final String emoji;
  final bool isSelected;
  const _EmojiRow({required this.emoji, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Text(emoji, style: TextStyle(fontSize: isSelected ? 28 : 20));
  }
}
