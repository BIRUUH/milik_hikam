import 'package:flutter/material.dart';

class OnboardingProgressIndicator extends StatelessWidget {
  const OnboardingProgressIndicator({
    super.key,
    required this.total,
    required this.currentIndex,
  });

  final int total;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List<Widget>.generate(
        total,
        (index) => Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == total - 1 ? 0 : 8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              height: 6,
              decoration: BoxDecoration(
                color: index == currentIndex
                    ? Colors.white
                    : const Color(0xFFD9D9D9),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
