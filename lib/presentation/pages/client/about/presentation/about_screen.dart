import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/about_repository.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/refresh_list.dart';
import 'package:eco_task/presentation/public/widgets/smart_loading.dart';

import '../bloc/bloc.dart';

/// "Biz haqimizda": a picture slot and the company headline and paragraphs. Provides [AboutBloc].
class AboutScreen extends StatelessWidget {
  /// Builds the screen.
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => AboutBloc(repository: RepositoryProvider.of<AboutRepository>(ctx))..add(const AboutStarted()),
      child: const _AboutView(),
    );
  }
}

/// Renders the bar and the page content.
class _AboutView extends StatelessWidget {
  /// Builds the view.
  const _AboutView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AboutBloc, AboutState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<AboutBloc>();
        final info = state.info;
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(title: TrWords.coMenuAbout.tr()),
              Expanded(
                child: state.status.isLoading
                    ? Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: const SmartLoading(count: 2),
                      )
                    : RefreshList(
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                        gap: 16,
                        onRefresh: () async {
                          bloc.add(const AboutStarted());
                          await bloc.stream.firstWhere((s) => !s.status.isLoading);
                        },
                        isError: state.status.isError,
 errorPlaceholder: ErrorState.of(state.failure, onRetry: () => bloc.add(const AboutStarted())),
 emptyPlaceholder: EmptyView(icon: AppIcons.info, title: TrWords.coAboutEmpty.tr()),
                        children: info == null || info.paragraphs.isEmpty && info.title.isEmpty
                            ? const []
                            : [
                                const _PictureSlot(),
                                Text(
                                  info.title,
                                  style: theme.textStyle.copyWith(
                                    fontSize: 22.sp,
                                    height: 28 / 22,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                for (final p in info.paragraphs)
                                  Text(
                                    p,
                                    style: theme.textStyle.copyWith(
                                      height: 22 / 15,
                                      fontWeight: FontWeight.w400,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                              ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The tinted rectangle where the company picture goes (the design leaves the picture to the owner).
class _PictureSlot extends StatelessWidget {
  /// Builds the slot.
  const _PictureSlot();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180.h,
      decoration: BoxDecoration(color: theme.primaryTint, borderRadius: 18.circular),
      alignment: Alignment.center,
      child: Semantics(
        label: TrWords.coAboutPhoto.tr(),
        child: AppIcon(AppIcons.image, size: 40.sp, color: theme.primaryDark),
      ),
    );
  }
}
