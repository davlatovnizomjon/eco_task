import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';

/// "Instagramda kuzating": the green-tinted card with the account name; the whole card opens the Instagram page.
class InstagramCard extends StatelessWidget {
  /// Account name as shown (`@ecotask`).
  final String handle;

  /// Address of the page.
  final String url;

  /// Builds the card.
  const InstagramCard({super.key, required this.handle, required this.url});

  /// Opens the page outside the app; a failure is reported as a toast.
  Future<void> _open(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      // Reported below, like a refused launch.
    }
    if (!opened && context.mounted) showScreenResponse(context, const UnExpectedErrorResponse());
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: theme.primaryTint,
      borderRadius: 18.circular,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: Padding(
          padding: 14.w.all,
          child: Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.primary,
                  borderRadius: 14.circular,
                  boxShadow: [
                    BoxShadow(color: theme.primary.withValues(alpha: 0.35), offset: Offset(0, 4.h), blurRadius: 12.r),
                  ],
                ),
                child: AppIcon(AppIcons.camera, size: 24.sp, color: theme.onPrimary),
              ),
              14.w.width,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2.h,
                  children: [
                    Text(
                      TrWords.coAboutFollow.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyle.copyWith(height: 20 / 15, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      handle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textStyle.copyWith(
                        fontSize: 13.sp,
                        height: 18 / 13,
                        fontWeight: FontWeight.w500,
                        color: theme.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              14.w.width,
              Container(
                height: 32.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: theme.cardColor, borderRadius: 16.circular),
                child: Text(
                  TrWords.coAboutGo.tr(),
                  style: theme.textStyle.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w600, color: theme.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
