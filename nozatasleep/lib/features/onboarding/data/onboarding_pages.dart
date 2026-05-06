import 'package:flutter/widgets.dart';

import '../models/onboarding_page_data.dart';

const List<OnboardingPageData> onboardingPages = <OnboardingPageData>[
  OnboardingPageData(
    title: 'Your dreams just got an upgrade',
    imageAssetPath: 'assets/figma/iPhone 16 Pro Max - 4.png',
    imageWidth: 360,
    imageHeight: 360,
    imageAnchor: Alignment.bottomRight,
    imageOffset: Offset(72, 92),
    imageCropAlignment: Alignment(1, 1.28),
  ),
  OnboardingPageData(
    title: 'Better sleep, brighter mornings',
    imageAssetPath: 'assets/figma/iPhone 16 Pro Max - 5.png',
    imageWidth: 360,
    imageHeight: 360,
    imageAnchor: Alignment.bottomCenter,
    imageOffset: Offset(0, 88),
    imageCropAlignment: Alignment(0, 1.22),
  ),
  OnboardingPageData(
    title: 'Rest easy, we will take care of the details',
    imageAssetPath: 'assets/figma/iPhone 16 Pro Max - 6.png',
    imageWidth: 360,
    imageHeight: 360,
    imageAnchor: Alignment.center,
    imageOffset: Offset(0, -32),
    imageCropAlignment: Alignment(0, -0.1),
  ),
];
