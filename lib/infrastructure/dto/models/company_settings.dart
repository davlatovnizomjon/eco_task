/// The company's switches the owner sets in the settings tab.
class CompanySettings {
  /// True when a client's new order skips the confirmation step.
  final bool autoAccept;

  /// Currency new tasks start with: `USD` or `UZS`.
  final String currency;

  /// Builds the settings.
  const CompanySettings({this.autoAccept = false, this.currency = 'USD'});

  /// Parses `GET legal/settings/`.
  factory CompanySettings.fromJson(Map<String, dynamic> json) => CompanySettings(
    autoAccept: json['auto_accept_orders'] == true,
    currency: '${json['default_currency'] ?? 'USD'}'.toUpperCase(),
  );

  /// Copy with the given fields replaced.
  CompanySettings copyWith({bool? autoAccept, String? currency}) =>
      CompanySettings(autoAccept: autoAccept ?? this.autoAccept, currency: currency ?? this.currency);
}

/// One text the owner edits: the terms, the privacy policy or the About page.
class CompanyText {
  /// Headline (the About page; empty for the long texts).
  final String title;

  /// The text itself (paragraphs separated by blank lines).
  final String message;

  /// About page: public address of the picture.
  final String imageUrl;

  /// About page: Instagram handle or address as the owner typed it.
  final String instagram;

  /// Builds a text.
  const CompanyText({this.title = '', this.message = '', this.imageUrl = '', this.instagram = ''});

  /// Parses `GET legal/<kind>/`.
  factory CompanyText.fromJson(Map<String, dynamic> json) => CompanyText(
    title: '${json['title'] ?? ''}',
    message: '${json['message'] ?? ''}',
    imageUrl: '${json['image_url'] ?? ''}',
    instagram: '${json['instagram'] ?? ''}'.replaceFirst('@', ''),
  );
}
