import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/onboarding_page_data.dart';

class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({super.key, required this.page});

  final OnboardingPageData page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 28, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            page.title,
            style: GoogleFonts.baloo2(
              color: Colors.white,
              fontSize: 44,
              height: 1.04,
              fontWeight: FontWeight.w900,
              shadows: const <Shadow>[
                Shadow(
                  offset: Offset(0, 4),
                  blurRadius: 4,
                  color: Color(0x40000000),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Align(
                  alignment: page.imageAnchor,
                  child: Transform.translate(
                    offset: page.imageOffset,
                    child: SizedBox(
                      width: page.imageWidth,
                      height: page.imageHeight,
                      child: ClipRect(
                        child: Image.asset(
                          page.imageAssetPath,
                          fit: BoxFit.cover,
                          alignment: page.imageCropAlignment,
                          filterQuality: FilterQuality.medium,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
