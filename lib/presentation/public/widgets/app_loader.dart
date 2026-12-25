import 'package:flutter/foundation.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:eco_task/constants/constants.dart';

/// Platform-adaptive loading spinner.
///
/// iOS: [CupertinoActivityIndicator] (native grey spinning wheel).
/// Android / other: [CircularProgressIndicator] with the brand primary color. A [color] overrides the default on both
/// (the white spinner of a green button, for instance).
class AppLoader extends StatelessWidget {
  /// Diameter of the spinner (defaults to 24).
  final double size;

  /// Color of the spinner; null keeps the platform default (system grey on iOS, the brand green on Android).
  final Color? color;

  const AppLoader({super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return CupertinoActivityIndicator(radius: size / 2, color: color);
    }

    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        valueColor: AlwaysStoppedAnimation<Color>(color ?? theme.primary),
      ),
    );
  }
}
