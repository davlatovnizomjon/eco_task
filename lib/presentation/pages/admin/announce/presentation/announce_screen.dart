import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/company_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';

import '../bloc/bloc.dart';

/// "E’lon yuborish" (board 5.9): the audience pills, the title, the text and a pinned "Yuborish" button, active once
/// both fields hold text. Closes with a toast naming how many people got the announcement. Provides [AnnounceBloc].
class AnnounceScreen extends StatelessWidget {
  /// Builds the screen.
  const AnnounceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => AnnounceBloc(repository: RepositoryProvider.of<CompanyRepository>(ctx)),
      child: const _AnnounceView(),
    );
  }
}

/// Renders the form.
class _AnnounceView extends StatelessWidget {
  /// Builds the view.
  const _AnnounceView();

  @override
  Widget build(BuildContext context) {
    final audiences = [
      ('all', TrWords.csAnAll.tr()),
      ('workers', TrWords.csAnWorkers.tr()),
      ('managers', TrWords.csAnManagers.tr()),
      ('clients', TrWords.csAnClients.tr()),
    ];
    return BlocConsumer<AnnounceBloc, AnnounceState>(
      listenWhen: (prev, cur) => cur.response != null || cur.recipients != null,
      listener: (context, state) {
        if (state.response != null) showScreenResponse(context, state.response!);
        if (state.recipients != null) {
          showToast(context, TrWords.csAnSent.tr(args: ['${state.recipients}']), kind: ToastKind.success);
          context.pop();
        }
      },
      builder: (context, state) {
        final bloc = context.read<AnnounceBloc>();
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(title: TrWords.csAnTitle.tr()),
              Expanded(
                child: ListView(
                  primary: false,
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                  children: [
                    Text(TrWords.csAnTo.tr(), style: theme.fieldLabel),
                    8.h.height,
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        for (final (value, label) in audiences)
                          Semantics(
                            button: true,
                            selected: state.audience == value,
                            child: Material(
                              color: state.audience == value ? theme.primary : theme.cardColor,
                              borderRadius: 20.circular,
                              clipBehavior: Clip.antiAlias,
                              shape: StadiumBorder(
                                side: BorderSide(color: state.audience == value ? theme.primary : theme.line),
                              ),
                              child: InkWell(
                                onTap: () => bloc.add(AnnounceAudienceChanged(value)),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                                  child: Text(
                                    label,
                                    style: theme.textStyle.copyWith(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w600,
                                      color: state.audience == value ? theme.onPrimary : theme.text,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    16.h.height,
                    InputBox(
                      title: TrWords.csAnName.tr(),
                      hint: TrWords.csAnNameHint.tr(),
                      onChanged: (v) => bloc.add(AnnounceTitleChanged(v)),
                    ),
                    16.h.height,
                    InputBox(
                      title: TrWords.csAnText.tr(),
                      hint: TrWords.csAnTextHint.tr(),
                      lines: 5,
                      onChanged: (v) => bloc.add(AnnounceBodyChanged(v)),
                    ),
                  ],
                ),
              ),
              Padding(
                // 34 above the screen edge on iOS, as on the board; elsewhere the system navigation bar is added.
                padding: EdgeInsets.fromLTRB(
                  16.w,
                  0,
                  16.w,
                  34.h + (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).padding.bottom),
                ),
                child: PrimaryButton(
                  text: TrWords.csAnSend.tr(),
                  height: 52.h,
                  isLoading: state.status.isLoading,
                  onPressed: state.canSend && !state.status.isLoading ? () => bloc.add(const AnnounceSent()) : null,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
