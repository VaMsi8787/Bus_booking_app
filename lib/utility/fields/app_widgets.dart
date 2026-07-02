import 'package:flutter/material.dart';
import '../colors/app_colors.dart';
import '../font/app_text_styles.dart';

// Primary Button
class AppPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final double? width;
  final double height;

  const AppPrimaryButton({
    super.key,
    required this.text,
    required this.onTap,
    this.width,
    this.height = 54,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(text, style: AppTextStyles.buttonText),
      ),
    );
  }
}

// Input Field
class AppInputField extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final Widget? prefixIcon;

  const AppInputField({
    super.key,
    required this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.suffixIcon,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.greyBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.labelGrey,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          suffixIcon: suffixIcon,
          prefixIcon: prefixIcon,
        ),
      ),
    );
  }
}

// Back Button AppBar
class AppBarWithBack extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final List<Widget>? actions;
  final Color backgroundColor;
  final double leadingLeftMargin;

  const AppBarWithBack({
    super.key,
    this.title,
    this.actions,
    this.backgroundColor = AppColors.white,
    this.leadingLeftMargin = 8,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor,
      elevation: 0,
      leadingWidth: 48 + leadingLeftMargin,
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          margin: EdgeInsets.fromLTRB(leadingLeftMargin, 8, 8, 8),
          decoration: BoxDecoration(
            color: AppColors.greyBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new,
            size: 18,
            color: AppColors.textDark,
          ),
        ),
      ),
      title: title != null
          ? Text(title!, style: AppTextStyles.appBarTitle)
          : null,
      centerTitle: true,
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56);
}

// Star Rating Row
class StarRatingRow extends StatelessWidget {
  final double rating;
  final double size;
  final bool interactive;
  final Function(int)? onRatingSelected;

  const StarRatingRow({
    super.key,
    required this.rating,
    this.size = 20,
    this.interactive = false,
    this.onRatingSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: interactive && onRatingSelected != null
              ? () => onRatingSelected!(index + 1)
              : null,
          child: Icon(
            index < rating ? Icons.star : Icons.star_border,
            color: index < rating ? AppColors.starYellow : AppColors.grey,
            size: size,
          ),
        );
      }),
    );
  }
}

// Rating Badge (green pill)
class RatingBadge extends StatelessWidget {
  final double rating;
  const RatingBadge({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.ratingGreen,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, color: AppColors.white, size: 14),
          const SizedBox(width: 4),
          Text(
            rating.toString(),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// Journey Time Row (10:00 --06Hrs-- 14:00)
class JourneyTimeRow extends StatelessWidget {
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final String? fromCity;
  final String? toCity;

  const JourneyTimeRow({
    super.key,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    this.fromCity,
    this.toCity,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(departureTime, style: AppTextStyles.timeLarge),
            if (fromCity != null)
              Text(fromCity!, style: AppTextStyles.bodySmall),
          ],
        ),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.circle, color: AppColors.green, size: 10),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.grey,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
                  Text(
                    duration,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textGrey,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.grey,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  ),
                  const Icon(Icons.circle, color: Colors.blue, size: 10),
                ],
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(arrivalTime, style: AppTextStyles.timeLarge),
            if (toCity != null) Text(toCity!, style: AppTextStyles.bodySmall),
          ],
        ),
      ],
    );
  }
}

// Gender Badge
class GenderBadge extends StatelessWidget {
  final String gender;
  const GenderBadge({super.key, required this.gender});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person, size: 12, color: Colors.blue),
          const SizedBox(width: 4),
          Text(
            gender,
            style: const TextStyle(fontSize: 11, color: Colors.blue),
          ),
        ],
      ),
    );
  }
}

// Support icon button
class SupportIconButton extends StatelessWidget {
  const SupportIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.divider),
      ),
      child: const Icon(
        Icons.support_agent,
        size: 22,
        color: AppColors.primaryDark,
      ),
    );
  }
}

// Section Divider
class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(color: AppColors.divider, thickness: 0.8);
  }
}
