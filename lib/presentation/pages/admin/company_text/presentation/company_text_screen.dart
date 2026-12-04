import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/company_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';

import '../bloc/bloc.dart';

/// Editor of one public text (boards 5.11–5.13): "Biz haqimizda" has a headline, a text and the Instagram link; the terms
/// and the privacy policy are one long text. "Saqlash" is pinned at the bottom and publishes it. Provides
/// [CompanyTextBloc] for [kind].
class CompanyTextScreen extends StatelessWidget {
  /// `about`, `terms` or `privacy`.
  final String kind;

  /// Builds the screen.
  const CompanyTextScreen({super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          CompanyTextBloc(repository: RepositoryProvider.of<CompanyRepository>(ctx), kind: kind)
            ..add(const CompanyTextStarted()),
      child: _CompanyTextView(kind: kind),
    );
  }
}

/// Renders the bar, the fields and the save button.
class _CompanyTextView extends StatefulWidget {
  /// Which text is edited.
  final String kind;

  /// Builds the view.
  const _CompanyTextView({required this.kind});

  @override
  State<_CompanyTextView> createState() => _CompanyTextViewState();
}

/// Owns the text controllers, filled once the published text arrives.
class _CompanyTextViewState extends State<_CompanyTextView> {
  /// Headline controller.
  final _title = TextEditingController();

  /// Text controller.
  final _message = TextEditingController();

  /// Instagram link controller.
  final _instagram = TextEditingController();

  /// True once the controllers were filled from the loaded text.
  bool _filled = false;

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    _instagram.dispose();
    super.dispose();
  }

  /// Title of the bar.
  String get _barTitle => switch (widget.kind) {
    'about' => TrWords.csAbout.tr(),
    'terms' => TrWords.csTerms.tr(),
    _ => TrWords.csPrivacy.tr(),
  };

  @override
  Widget build(BuildContext context) {
    final about = widget.kind == 'about';
    return BlocConsumer<CompanyTextBloc, CompanyTextState>(
      listenWhen: (prev, cur) => cur.response != null || cur.saved || (!prev.loaded && cur.loaded),
      listener: (context, state) {
        if (state.response != null) showScreenResponse(context, state.response!);
        if (state.loaded && !_filled) {
          _filled = true;
          _title.text = state.title;
          _message.text = state.message;
          _instagram.text = state.instagram;
        }
        if (state.saved) {
          showToast(context, TrWords.csSaved.tr(), kind: ToastKind.success);
          context.pop();
        }
      },
      builder: (context, state) {
        final bloc = context.read<CompanyTextBloc>();
        void edit() =>
            bloc.add(CompanyTextEdited(title: _title.text, message: _message.text, instagram: _instagram.text));
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(title: _barTitle),
              Expanded(
                child: !state.loaded
                    ? (state.status.isError
                          ? EmptyView(
                              title: TrWords.cLoadFailed.tr(),
                              message: TrWords.cLoadFailedDesc.tr(),
                              icon: AppIcons.alert,
                              onRetry: () => bloc.add(const CompanyTextStarted()),
                            )
                          : const Center(child: AppLoader()))
                    : ListView(
                        primary: false,
                        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                        children: [
                          if (about) ...[
                            InputBox(
                              controller: _title,
                              title: TrWords.csAbHead.tr(),
                              hint: TrWords.csAbHeadHint.tr(),
                              onChanged: (_) => edit(),
                            ),
                            16.h.height,
                          ],
                          InputBox(
                            controller: _message,
                            title: about ? TrWords.csAbText.tr() : null,
                            hint: TrWords.csAbTextHint.tr(),
                            lines: about ? 6 : 16,
                            onChanged: (_) => edit(),
                          ),
                          if (!about) ...[8.h.height, Text(TrWords.csTxtHelp.tr(), style: theme.cardSubtitle)],
                          if (about) ...[
                            16.h.height,
                            InputBox(
                              controller: _instagram,
                              title: TrWords.csAbInsta.tr(),
                              hint: TrWords.csAbInstaHint.tr(),
                              inputType: TextInputType.url,
                              onChanged: (_) => edit(),
                            ),
                            8.h.height,
                            Text(TrWords.csAbInstaHelp.tr(), style: theme.cardSubtitle),
                          ],
                        ],
                      ),
              ),
              if (state.loaded)
                Padding(
                  // 34 above the screen edge on iOS, as on the board; elsewhere the system navigation bar is added.
                  padding: EdgeInsets.fromLTRB(
                    16.w,
                    0,
                    16.w,
                    34.h +
                        (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).padding.bottom),
                  ),
                  child: PrimaryButton(
                    text: TrWords.csSave.tr(),
                    height: 52.h,
                    isLoading: state.status.isLoading,
                    onPressed: state.message.trim().isEmpty || state.status.isLoading
                        ? null
                        : () => bloc.add(const CompanyTextSaved()),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
