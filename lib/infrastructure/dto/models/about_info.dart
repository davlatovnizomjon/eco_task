/// The company's "About us" page: a headline, its paragraphs, an optional picture and the Instagram account.
class AboutInfo {
  /// Headline of the page.
  final String title;

  /// Paragraphs in reading order.
  final List<String> paragraphs;

  /// Public address of the picture; empty when none is set.
  final String imageUrl;

  /// Instagram handle as shown (`@ecotask`); empty when none is set.
  final String instagram;

  /// Address of the Instagram page; empty when none is set.
  final String instagramUrl;

  /// Builds the page content from its parts.
  const AboutInfo({
    required this.title,
    required this.paragraphs,
    this.imageUrl = '',
    this.instagram = '',
    this.instagramUrl = '',
  });

  /// Parses `GET legal/about/` (`message` holds paragraphs separated by blank lines).
  factory AboutInfo.fromJson(Map<String, dynamic> json) => AboutInfo(
    title: '${json['title'] ?? ''}',
    paragraphs: [
      for (final p in '${json['message'] ?? ''}'.split(RegExp(r'\n\s*\n')))
        if (p.trim().isNotEmpty) p.trim(),
    ],
    imageUrl: '${json['image_url'] ?? ''}',
    instagram: '${json['instagram'] ?? ''}',
    instagramUrl: '${json['instagram_url'] ?? ''}',
  );
}
