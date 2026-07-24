/// OnboardingPageData — content for a single onboarding slide.
class OnboardingPageData {
  final String imageUrl;
  final String title;
  final String description;

  const OnboardingPageData({
    required this.imageUrl,
    required this.title,
    required this.description,
  });
}

/// The three onboarding slides. Only slide 1 was captured in the Figma
/// export; slides 2–3 follow the same structure with placeholder copy
/// until final content/assets are supplied.
const List<OnboardingPageData> onboardingPages = [
  OnboardingPageData(
    imageUrl:
        'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=900',
    title: 'Visualize Furniture\nin Your Room',
    description:
        'Use AR to see exactly how any piece looks in your space before buying.',
  ),
  OnboardingPageData(
    imageUrl:
        'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=900',
    title: 'Discover Your\nPerfect Style',
    description:
        'Browse curated collections tailored to your taste and living space.',
  ),
  OnboardingPageData(
    imageUrl:
        'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=900',
    title: 'Design With\nAI Assistance',
    description:
        'Get smart recommendations and generate room designs in seconds.',
  ),
];
