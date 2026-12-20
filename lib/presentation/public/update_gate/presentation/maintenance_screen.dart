import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';

import '../bloc/bloc.dart';

/// Full-screen "technical work in progress" wall shown ONLY while the version endpoint's release is flagged `is_maintenance`
/// (a failing request never raises it). It covers every screen of the app and has one action: "Qayta urinish", which asks
/// the version endpoint again.
class MaintenanceScreen extends StatelessWidget {
  /// Builds the wall.
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) => const _MaintenanceBody();
}

/// The wall's content; it reads the update bloc so the retry button follows the request.
class _MaintenanceBody extends StatelessWidget {
  /// Builds the content.
  const _MaintenanceBody();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: theme.background,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: 32.w.horizontal,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 168.w,
                        height: 168.w,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: theme.primaryTint.withValues(alpha: 0.45),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              margin: 22.w.all,
                              decoration: BoxDecoration(
                                color: theme.primaryTint.withValues(alpha: 0.8),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              width: 84.w,
                              height: 84.w,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.primary,
                                borderRadius: 26.circular,
                                boxShadow: [
                                  BoxShadow(
                                    offset: const Offset(0, 12),
                                    blurRadius: 28,
                                    color: theme.primary.withValues(alpha: 0.35),
                                  ),
                                ],
                              ),
                              child: AppIcon(AppIcons.tool, size: 40.sp, color: theme.onPrimary),
                            ),
                          ],
                        ),
                      ),
                      26.h.height,
                      Text(
                        TrWords.maintTitle.tr(),
                        textAlign: TextAlign.center,
                        style: theme.textStyle.copyWith(
                          fontSize: 22.sp,
                          height: 28 / 22,
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation.weight(650)],
                          letterSpacing: -0.22,
                        ),
                      ),
                      14.h.height,
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 311.w),
                        child: Text(
                          TrWords.maintBody.tr(),
                          textAlign: TextAlign.center,
                          style: theme.textStyle.copyWith(
                            fontWeight: FontWeight.w400,
                            height: 22 / 15,
                            color: theme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 36.h),
              child: BlocBuilder<UpdateBloc, UpdateState>(
                buildWhen: (previous, current) => previous.retrying != current.retrying,
                builder: (context, state) => PrimaryButton(
                  text: TrWords.cRetry.tr(),
                  icon: AppIcons.refresh,
                  height: 48.h,
                  isLoading: state.retrying,
                  onPressed: state.retrying ? null : () => context.read<UpdateBloc>().add(const UpdateRequested()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
