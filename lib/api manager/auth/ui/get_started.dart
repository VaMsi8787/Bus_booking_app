import 'package:flutter/material.dart';
import '../../../../utility/colors/app_colors.dart';
import '../../../../utility/font/app_text_styles.dart';
import '../../../../utility/fields/app_routes.dart';

class GetStarted extends StatefulWidget {
  const GetStarted({super.key});

  @override
  State<GetStarted> createState() => _GetStartedState();
}

class _GetStartedState extends State<GetStarted> {
  bool _hasNavigated = false;

  void _openPhoneScreen() {
    if (_hasNavigated) return;
    _hasNavigated = true;
    Navigator.pushReplacementNamed(context, AppRoutes.enterPhone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            children: [
              const SizedBox(height: 38),
              const Text(
                'WeeBus',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Image.asset(
                'assets/images/get_started.png',
                width: double.infinity,
                height: 280,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.people_alt_outlined,
                  size: 140,
                  color: AppColors.primaryDark.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 38),
              RichText(
                textAlign: TextAlign.center,
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Get Moving with ',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    TextSpan(
                      text: 'Wee Bus\n',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    TextSpan(
                      text: "Don't Wait, Ride in Style!",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Lorem Ipsum is simply dummy text of the printing\nand typesetting industry. Lorem Ipsum has been\nthe industry standard',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(height: 1.45),
              ),
              const Spacer(),
              FractionallySizedBox(
                widthFactor: 0.75,
                child: _SlideGetStartedButton(onComplete: _openPhoneScreen),
              ),
              const SizedBox(height: 34),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideGetStartedButton extends StatefulWidget {
  final VoidCallback onComplete;

  const _SlideGetStartedButton({required this.onComplete});

  @override
  State<_SlideGetStartedButton> createState() => _SlideGetStartedButtonState();
}

class _SlideGetStartedButtonState extends State<_SlideGetStartedButton> {
  double _value = 0;

  void _completeSlide() {
    setState(() => _value = 1);
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    const double height = 54;
    const double knobSize = 46;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = constraints.maxWidth - knobSize - 8;
        final left = 4 + (_value.clamp(0, 1) * maxDrag);

        void updateDrag(Offset localPosition) {
          final nextValue = ((localPosition.dx - knobSize / 2 - 4) / maxDrag)
              .clamp(0.0, 1.0);
          setState(() => _value = nextValue);
          if (nextValue >= 0.82) {
            _completeSlide();
          }
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (details) => updateDrag(details.localPosition),
          onHorizontalDragUpdate: (details) =>
              updateDrag(details.localPosition),
          onHorizontalDragEnd: (_) {
            if (_value >= 0.82) {
              _completeSlide();
            } else {
              setState(() => _value = 0);
            }
          },
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Text(
                  'Slide to Get Started',
                  style: AppTextStyles.buttonText,
                ),
                Positioned(
                  left: left,
                  child: Container(
                    width: knobSize,
                    height: knobSize,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.arrow_forward,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
