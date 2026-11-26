/// The company's "About us" page: a headline and its paragraphs.
class AboutInfo {
  /// Headline of the page.
  final String title;

  /// Paragraphs in reading order.
  final List<String> paragraphs;

  /// Builds the page content from its parts.
  const AboutInfo({required this.title, required this.paragraphs});

  /// Parses `GET legal/about/` (`message` holds paragraphs separated by blank lines).
  factory AboutInfo.fromJson(Map<String, dynamic> json) => AboutInfo(
    title: '${json['title'] ?? ''}',
    paragraphs: [
      for (final p in '${json['message'] ?? ''}'.split(RegExp(r'\n\s*\n')))
        if (p.trim().isNotEmpty) p.trim(),
    ],
  );
}
