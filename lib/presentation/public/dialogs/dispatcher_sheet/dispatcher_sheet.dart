import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/infrastructure/repository/support_repository.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

import 'bloc/bloc.dart';
import 'widgets/contact_row.dart';
import 'widgets/contact_skeleton.dart';
import 'widgets/dispatcher_error.dart';
import 'widgets/dispatcher_header.dart';

/// "Dispetcher" bottom sheet shared by the four roles and the maintenance screen: a grab handle, the title with the
/// working hours and a close button, then a card with the ways to reach the dispatcher — call the phone, write in
/// Telegram. It owns a [DispatcherBloc]: opening the sheet requests the contacts (`GET support/`), a skeleton shows while
/// they load, an empty text when none are published and a retry button when the request fails. A way without a value
/// is hidden.
class DispatcherSheet extends StatelessWidget {
  /// Builds the sheet; use [show] to open it.
  const DispatcherSheet({super.key});

  /// Opens the sheet over [context]; the contacts request goes out on every opening.
  static Future<void> show(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: theme.cardColor,
    barrierColor: const Color(0x380A140F),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: 24.circularRadius)),
    builder: (_) => const DispatcherSheet(),
  );

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          DispatcherBloc(repository: RepositoryProvider.of<SupportRepository>(ctx))..add(const DispatcherStarted()),
      child: const _SheetView(),
    );
  }
}

/// Renders the handle, the header and the card for the current [DispatcherState].
class _SheetView extends StatelessWidget {
  /// Builds the view.
  const _SheetView();

  /// Leaves the app for [url] (the dialer for `tel:`, Telegram or the browser for `https:`). The sheet closes once the
  /// other app took over; when nothing can open [url], the sheet stays and a toast says so.
  Future<void> _open(BuildContext context, String url) async {
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!context.mounted) return;
    if (opened) {
      Navigator.pop(context);
      return;
    }
    showTopToast(
      context,
      icon: AppIcons.alert,
      tone: StatusTone.warn,
      title: TrWords.cLoadFailed.tr(),
      message: TrWords.coDispOpenFail.tr(),
    );
  }

  /// The card (or the empty / retry text) for [state].
  Widget _body(BuildContext context, DispatcherState state) {
    final c = state.contact;
    if (state.status == ScreenStatus.error) {
      // Any failure (no internet, server, timeout) reads the same here: one error state with a retry button.
      return DispatcherError(onRetry: () => context.read<DispatcherBloc>().add(const DispatcherStarted()));
    }
    if (c != null && c.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: Text(TrWords.coDispEmpty.tr(), style: theme.cardSubtitle),
      );
    }
    // A Material (not a colored Container) so the rows' ink splash is painted above the card's fill.
    return Material(
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: 18.circular,
        side: BorderSide(color: theme.line),
      ),
      child: Column(
        children: [
          if (c == null)
            // The placeholders shimmer like every other loading state of the app.
            const ContactSkeleton()
          else ...[
            if (c.phone.isNotEmpty)
              ContactRow(
                first: true,
                icon: AppIcons.phone,
                tone: StatusTone.primary,
                label: TrWords.coDispCall.tr(),
                value: PhoneFormatter.display(c.phone),
                onTap: () => _open(context, 'tel:${PhoneFormatter.apiValue(c.phone)}'),
              ),
            if (c.telegram.isNotEmpty)
              ContactRow(
                first: c.phone.isEmpty,
                icon: AppIcons.send,
                tone: StatusTone.info,
                label: TrWords.coDispTg.tr(),
                value: c.telegram,
                onTap: () => _open(context, 'https://t.me/${c.telegram.replaceFirst('@', '')}'),
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final description = context.select((DispatcherBloc b) => b.state.contact?.description ?? '');
    // True until the first answer (or failure) arrives: the subtitle then shimmers as a placeholder line.
    final loading = context.select(
      (DispatcherBloc b) => b.state.contact == null && b.state.status != ScreenStatus.error,
    );
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.w,
            height: 5.h,
            margin: EdgeInsets.only(top: 10.h, bottom: 4.h),
            decoration: BoxDecoration(color: theme.line, borderRadius: 3.circular),
          ),
          DispatcherHeader(description: description, loading: loading),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 34.h),
            child: BlocBuilder<DispatcherBloc, DispatcherState>(builder: _body),
          ),
        ],
      ),
    );
  }
}
