import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';

import '../app_icon.dart';
import '../auth_image.dart';

/// The one round avatar of the app, per the "Avatar" board: the person's picture filling the circle (a shimmer while it
/// loads); without one, their initials in white on a color picked by the first letter of the name, so a person has the
/// same color everywhere; without a name, a tinted circle with a person glyph.
class UserAvatar extends StatelessWidget {
  /// The person to draw.
  final UserRef user;

  /// Diameter; defaults to 32.w.
  final double? size;

  /// Builds the avatar.
  const UserAvatar(this.user, {super.key, this.size});

  /// A file path instead of an address: only the mock backend answers a photo this way (the live one gives a public
  /// URL), and its bytes come from the app's own client.
  static final _uploaded = RegExp(r'^/api/v1/files/(\d+)/$');

  /// The six avatar colors: green, brown, blue, plum, olive, purple (the same in light and dark).
  static const _palette = [
    Color(0xFF2F6B4F),
    Color(0xFF8A5530),
    Color(0xFF3A5E9E),
    Color(0xFF8A3D5C),
    Color(0xFF5E6230),
    Color(0xFF5B4A8F),
  ];

  /// The Uzbek Latin alphabet in order; the colors repeat along it. `O‘ G‘ Sh Ch Ng` count as one letter.
  static const _alphabet = [
    'A', 'B', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N', 'O', 'P', //
    'Q', 'R', 'S', 'T', 'U', 'V', 'X', 'Y', 'Z', 'O‘', 'G‘', 'SH', 'CH', 'NG',
  ];

  /// Every apostrophe people type in `O‘` and `G‘`.
  static final _apostrophes = RegExp('[\u2018\u2019\u02BB\u02BC\u0027\u0060]');

  /// Color of the initials circle for [name]: by its first letter; a letter outside the alphabet (Cyrillic, a digit)
  /// still maps to a stable color.
  static Color colorOf(String name) {
    final text = name.trim().toUpperCase().replaceAll(_apostrophes, '‘');
    if (text.isEmpty) return _palette.first;
    final pair = text.length > 1 ? text.substring(0, 2) : '';
    var index = _alphabet.indexOf(pair);
    if (index < 0) index = _alphabet.indexOf(text[0]);
    // The board starts with green on G; A, the first letter, is brown.
    return _palette[((index < 0 ? text.codeUnitAt(0) : index) + 1) % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final diameter = size ?? 32.w;

    /// File id of an uploaded photo; null for a public address or no photo.
    final fileId = int.tryParse(_uploaded.firstMatch(user.avatarUrl)?.group(1) ?? '');
    final named = user.name.trim().isNotEmpty;

    /// Initials or the person glyph: shown without a photo and when the photo cannot be loaded.
    final Widget face = named
        ? Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(color: colorOf(user.name), shape: BoxShape.circle),
            child: Text(
              user.initials,
              // Small circles need relatively larger letters; a single letter may be a little bigger still.
              style: theme.badgeText.copyWith(
                fontSize:
                    diameter *
                    (diameter <= 24.w ? 0.42 : (diameter <= 32.w ? 0.375 : 0.34)) *
                    (user.initials.length == 1 ? 1.1 : 1),
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFFFFFF),
                letterSpacing: 0.2,
              ),
            ),
          )
        : Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.primaryTint,
              shape: BoxShape.circle,
              border: Border.all(color: theme.primary.withValues(alpha: 0.3), width: 1.5),
            ),
            child: AppIcon(AppIcons.user, size: diameter * 0.44, color: theme.primary),
          );

    /// Shimmering circle while the photo is on its way.
    final loading = Shimmer.fromColors(
      baseColor: theme.cardColorLight,
      highlightColor: theme.cardColor,
      child: Container(
        decoration: BoxDecoration(color: theme.cardColorLight, shape: BoxShape.circle),
      ),
    );

    return SizedBox.square(
      dimension: diameter,
      child: fileId != null
          ? ClipOval(
              child: AuthImage(fileId, placeholder: loading, fallback: face),
            )
          : user.avatarUrl.isNotEmpty
          ? ClipOval(
              child: CachedNetworkImage(
                imageUrl: user.avatarUrl,
                width: diameter,
                height: diameter,
                fit: BoxFit.cover,
                memCacheWidth: (diameter * MediaQuery.devicePixelRatioOf(context)).round(),
                fadeInDuration: const Duration(milliseconds: 150),
                placeholder: (_, _) => loading,
                errorWidget: (_, _, _) => face,
              ),
            )
          : face,
    );
  }
}
