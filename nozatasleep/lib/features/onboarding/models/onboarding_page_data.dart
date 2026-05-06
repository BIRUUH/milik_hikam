import 'package:flutter/widgets.dart';

class OnboardingPageData {
  const OnboardingPageData({
    required this.title,
    required this.imageAssetPath,
    required this.imageWidth,
    required this.imageHeight,
    required this.imageAnchor,
    required this.imageOffset,
    required this.imageCropAlignment,
  });

  final String title;
  final String imageAssetPath;
  final double imageWidth;
  final double imageHeight;
  final Alignment imageAnchor;
  final Offset imageOffset;
  final Alignment imageCropAlignment;
}
