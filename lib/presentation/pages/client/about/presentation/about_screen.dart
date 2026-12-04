import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/about_info.dart';
import 'package:eco_task/infrastructure/repository/about_repository.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/round_empty_state.dart';

import '../bloc/bloc.dart';
import 'widgets/instagram_card.dart';

/// "Biz haqimizda": the company picture (or the leaf placeholder) up to the top edge of the screen, collapsing into the
/// app bar on scroll, then the headline with its paragraphs, which rise in one after another, and the Instagram card
/// pinned at the bottom. A plain spinner while loading. Provides [AboutBloc].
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

/// Renders the page: loading, empty and error under the usual bar; the content with the picture behind a collapsing one.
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

        /// True when there is page content to draw.
        final filled = info != null && (info.title.isNotEmpty || info.paragraphs.isNotEmpty);

        // style-governor:exempt flutter-project-rules:pull-to-refresh — the owner asked for none on this page.
        return Scaffold(
          backgroundColor: filled ? theme.cardColor : theme.background,
          body: !filled
              ? Column(
                  children: [
                    InnerBar(title: TrWords.coMenuAbout.tr()),
                    Expanded(
                      child: state.status.isLoading
                          ? const Center(child: AppLoader(size: 28))
                          : state.status.isError
                          ? ErrorState.of(state.failure, onRetry: () => bloc.add(const AboutStarted()))
                          // Nothing published yet.
                          : Padding(
                              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 34.h),
                              child: RoundEmptyState(
                                icon: AppIcons.leaf,
                                title: TrWords.coAboutEmpty.tr(),
                                message: TrWords.coAboutEmptyD.tr(),
                              ),
                            ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Expanded(
                      child: CustomScrollView(
                        slivers: [
                          _AboutBar(imageUrl: info.imageUrl),
                          SliverFillRemaining(hasScrollBody: false, child: _Sheet(info: info)),
                        ],
                      ),
                    ),
                    // Pinned: the text scrolls under it, the card itself never moves. 34 under it clears the home
                    // indicator.
                    if (info.instagramUrl.isNotEmpty)
                      Container(
                        color: theme.cardColor,
                        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 34.h),
                        child: _Appear(
                          order: info.paragraphs.length + 1,
                          child: InstagramCard(handle: info.instagram, url: info.instagramUrl),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }
}

/// Height of the collapsed bar under the status bar.
const _barHeight = 52.0;

/// Height of the open picture under the status bar.
const _pictureHeight = 220.0;

/// The bar of a filled page. Open, the picture fills it up to the top edge of the screen with only a round back button
/// over it; scrolling up folds the picture away with a parallax, the bar turns solid and the title fades in.
class _AboutBar extends StatelessWidget {
  /// Public address of the picture; empty for none.
  final String imageUrl;

  /// Builds the bar.
  const _AboutBar({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    /// Height of the status bar, part of the bar in both states.
    final inset = MediaQuery.of(context).padding.top;
    final closed = inset + _barHeight.h;
    final open = inset + _pictureHeight.h;
    return SliverAppBar(
      pinned: true,
      toolbarHeight: _barHeight.h,
      expandedHeight: _pictureHeight.h,
      backgroundColor: theme.cardColor,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      flexibleSpace: LayoutBuilder(
        builder: (context, box) {
          /// 0 while the picture is fully open, 1 once only the bar is left.
          final t = ((open - box.maxHeight) / (open - closed)).clamp(0.0, 1.0);

          /// The bar turns solid over the second half of the way.
          final solid = Curves.easeIn.transform(((t - 0.5) * 2).clamp(0.0, 1.0));
          // White clock and battery while they lie on the picture; once the bar is solid they follow the theme.
          final onPicture = imageUrl.isNotEmpty && solid < 0.5;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: onPicture || theme.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // The picture moves at half the speed of the list.
                Positioned(
                  top: -(open - box.maxHeight) / 2,
                  left: 0,
                  right: 0,
                  height: open,
                  child: _Picture(url: imageUrl),
                ),
                // A light shade at the top keeps the status bar readable over any picture.
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: const Alignment(0, -0.2),
                        colors: [
                          const Color(0x59000000).withValues(alpha: 0.35 * (1 - solid)),
                          const Color(0x00000000),
                        ],
                      ),
                    ),
                  ),
                ),
                ColoredBox(color: theme.cardColor.withValues(alpha: solid)),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: _barHeight.h,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Opacity(
                        opacity: solid,
                        child: Text(
                          TrWords.coMenuAbout.tr(),
                          style: theme.textStyle.copyWith(fontSize: 17.sp, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                if (t > 0.98)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: ColoredBox(
                      color: theme.line,
                      child: SizedBox(height: 0.5.h),
                    ),
                  ),
                Positioned(
                  top: inset + 4.h,
                  left: 8.w,
                  child: Material(
                    // A round surface over the picture, which melts into the solid bar.
                    color: theme.cardColor.withValues(alpha: 0.9 * (1 - solid)),
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.maybePop(context),
                      child: SizedBox.square(
                        dimension: 44.w,
                        child: Center(
                          child: AppIcon(AppIcons.left, size: 28.sp, color: theme.primary),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Entrance of one block: it fades in while rising a little, each [order] starting a moment after the previous one.
class _Appear extends StatelessWidget {
  /// Position of the block in the sequence.
  final int order;

  /// The block.
  final Widget child;

  /// Builds the entrance.
  const _Appear({required this.order, required this.child});

  @override
  Widget build(BuildContext context) {
    /// Wait of this block as a share of its whole timeline.
    final delay = order * 90.0;
    final total = delay + 450;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total.round()),
      curve: Interval(delay / total, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(offset: Offset(0, (1 - value) * 18.h), child: child),
      ),
    );
  }
}

/// The picture of the company, filling its box; without one (or while it loads) a tinted area with the leaf tile.
class _Picture extends StatelessWidget {
  /// Public address of the picture; empty for none.
  final String url;

  /// Builds the picture.
  const _Picture({required this.url});

  @override
  Widget build(BuildContext context) {
    /// The "no picture" look.
    final placeholder = ColoredBox(
      color: theme.primaryTint,
      child: Center(
        child: Container(
          width: 72.w,
          height: 72.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: 22.circular,
            boxShadow: [
              BoxShadow(color: theme.primary.withValues(alpha: 0.18), offset: Offset(0, 6.h), blurRadius: 18.r),
            ],
          ),
          child: AppIcon(AppIcons.leaf, size: 36.sp, color: theme.primary),
        ),
      ),
    );
    return Semantics(
      image: true,
      label: TrWords.coAboutPhoto.tr(),
      child: SizedBox.expand(
        child: url.isEmpty
            ? placeholder
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                fadeInDuration: const Duration(milliseconds: 500),
                placeholder: (_, _) => placeholder,
                errorWidget: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

/// The white text area under the picture, filling at least the rest of the visible area.
class _Sheet extends StatelessWidget {
  /// Content of the page.
  final AboutInfo info;

  /// Builds the area.
  const _Sheet({required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: theme.cardColor,
      // The bottom gap clears the home indicator when there is no card under the text.
      padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, info.instagramUrl.isEmpty ? 34.h : 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14.h,
        children: [
          _Appear(
            order: 0,
            child: Text(
              info.title,
              style: theme.textStyle.copyWith(fontSize: 20.sp, height: 26 / 20, fontWeight: FontWeight.w700),
            ),
          ),
          for (final (i, p) in info.paragraphs.indexed)
            _Appear(
              order: i + 1,
              child: Text(
                p,
                style: theme.textStyle.copyWith(
                  height: 22 / 15,
                  fontWeight: FontWeight.w400,
                  color: theme.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
