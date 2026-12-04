import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/domain/common/enums/user_role.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/infrastructure/repository/team_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/dialogs/confirm_dialog.dart';
import 'package:eco_task/presentation/public/dialogs/public_dialog.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/app_loader.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/presentation/public/widgets/dialog_icon.dart';
import 'package:eco_task/presentation/public/widgets/empty_view.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';
import 'package:eco_task/presentation/public/widgets/segmented_tabs.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

import '../bloc/bloc.dart';
import 'dialogs/specialty_sheet.dart';

/// The account form (boards 5.4–5.7, 5.14): opens a new staff or client account, or edits one and can delete it.
/// Staff have the "Lavozim" segment and a specialty; clients an address. The button sits pinned at the bottom (with
/// "O‘chirish" above it when editing). Provides [MemberFormBloc] over the app-wide [TeamRepository].
class MemberFormScreen extends StatelessWidget {
  /// True when a client account is shown.
  final bool client;

  /// Id of the account being edited; null when opening a new one.
  final String? editId;

  /// Builds the form screen.
  const MemberFormScreen({super.key, required this.client, this.editId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) {
        final bloc = MemberFormBloc(
          repository: RepositoryProvider.of<TeamRepository>(ctx),
          client: client,
          editId: editId,
        );
        if (editId != null) bloc.add(const MemberFormStarted());
        return bloc;
      },
      child: const _MemberFormView(),
    );
  }
}

/// Renders the fields and runs the hand-over and delete dialogs.
class _MemberFormView extends StatefulWidget {
  /// Builds the form body.
  const _MemberFormView();

  @override
  State<_MemberFormView> createState() => _MemberFormViewState();
}

/// Owns the text controllers, filled once the edited account arrives.
class _MemberFormViewState extends State<_MemberFormView> {
  /// First name controller.
  final _first = TextEditingController();

  /// Last name controller.
  final _last = TextEditingController();

  /// Phone controller.
  final _phone = TextEditingController();

  /// Address controller (clients).
  final _address = TextEditingController();

  /// True once the controllers were filled from the loaded account.
  bool _filled = false;

  @override
  void dispose() {
    for (final c in [_first, _last, _phone, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Asks to confirm, then deletes the account.
  void _confirmDelete(BuildContext context, MemberFormBloc bloc, String name) {
    ConfirmDialog.show(
      context,
      icon: AppIcons.trash,
      title: (bloc.client ? TrWords.csDelClientT : TrWords.csDelStaffT).tr(),
      message: (bloc.client ? TrWords.csDelClientD : TrWords.csDelStaffD).tr(args: [name]),
      confirmText: TrWords.csDelete.tr(),
      onConfirm: () async => bloc.add(const MemberFormDeleted()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MemberFormBloc>();
    final editing = bloc.editId != null;
    final client = bloc.client;
    final title =
        (editing
                ? (client ? TrWords.csClientInfo : TrWords.csStaffInfo)
                : (client ? TrWords.csAddClient : TrWords.csAddStaff))
            .tr();
    return BlocConsumer<MemberFormBloc, MemberFormState>(
      listenWhen: (prev, cur) => cur.response != null || cur.created != null || cur.deleted || prev.seed != cur.seed,
      listener: (context, state) {
        if (state.response != null) showScreenResponse(context, state.response!);
        final seed = state.seed;
        if (seed != null && !_filled) {
          _filled = true;
          _first.text = state.first;
          _last.text = state.last;
          _phone.text = PhoneFormatter.display(seed.phone).replaceFirst(PhoneFormatter.countryPrefix, '').trim();
          _address.text = state.address;
        }
        if (state.deleted) {
          context.pop(true);
          return;
        }
        final created = state.created;
        if (created == null) return;
        if (editing) {
          context.pop(true);
          return;
        }
        // Hand-over dialog: the boss shares the sign-in (the phone's digits) and the temporary password.
        showCenterDialog(
          PublicDialog(
            icon: DialogIcon.green(),
            title: TrWords.csCredsT.tr(),
            subTitle: '${TrWords.teamLogin.tr()}: ${created.id}\n${TrWords.teamTempPwd.tr()}: ${state.password}',
            warningText: TrWords.teamShareCreds.tr(),
            onActiveBtnPressed: () => context.pop(),
          ),
          context,
          isCancelable: false,
        ).then((_) {
          if (context.mounted) context.pop(true);
        });
      },
      builder: (context, state) {
        if (editing && state.seed == null) {
          return Scaffold(
            backgroundColor: theme.background,
            body: Column(
              children: [
                InnerBar(title: title),
                Expanded(
                  child: state.status.isError
                      ? EmptyView(
                          title: TrWords.cLoadFailed.tr(),
                          message: TrWords.cLoadFailedDesc.tr(),
                          icon: AppIcons.alert,
                          onRetry: () => bloc.add(const MemberFormStarted()),
                        )
                      : const Center(child: AppLoader()),
                ),
              ],
            ),
          );
        }
        final busy = state.status.isLoading;
        final bottom =
            34.h + (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).padding.bottom);
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(title: title),
              Expanded(
                child: ListView(
                  primary: false,
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
                  children: [
                    Center(
                      child: UserAvatar(
                        state.seed?.ref ?? UserRef(id: 'new', name: '${state.first} ${state.last}'.trim()),
                        size: 88.w,
                      ),
                    ),
                    16.h.height,
                    InputBox(
                      controller: _first,
                      title: TrWords.csFirst.tr(),
                      hint: TrWords.csFirstHint.tr(),
                      errorText: state.visibleFirstError,
                      onChanged: (v) => bloc.add(MemberFormChanged(first: v)),
                    ),
                    16.h.height,
                    InputBox(
                      controller: _last,
                      title: TrWords.csLast.tr(),
                      hint: TrWords.csLastHint.tr(),
                      onChanged: (v) => bloc.add(MemberFormChanged(last: v)),
                    ),
                    16.h.height,
                    InputBox(
                      controller: _phone,
                      title: TrWords.csPhone.tr(),
                      inputType: TextInputType.phone,
                      prefixText: PhoneFormatter.countryPrefix,
                      hint: TrWords.coPPhoneHint.tr(),
                      hintColor: theme.grayText.withValues(alpha: 0.55),
                      inputFormatters: const [LocalPhoneInputFormatter()],
                      errorText: state.visiblePhoneError,
                      onChanged: (v) => bloc.add(MemberFormChanged(phone: v)),
                    ),
                    if (!editing) ...[
                      6.h.height,
                      Text(
                        (client ? TrWords.csPhoneClient : TrWords.csPhoneStaff).tr(),
                        style: theme.cardSubtitle.copyWith(fontSize: 13.sp),
                      ),
                    ],
                    if (!client) ...[
                      16.h.height,
                      Text(TrWords.csPosition.tr(), style: theme.fieldLabel),
                      6.h.height,
                      SegmentedTabs(
                        labels: [TrWords.csPosWorker.tr(), TrWords.csPosManager.tr()],
                        selected: state.role == UserRole.assistant ? 1 : 0,
                        onChanged: (i) =>
                            bloc.add(MemberFormRoleChanged(i == 1 ? UserRole.assistant : UserRole.worker)),
                      ),
                      16.h.height,
                      Text(TrWords.csSpecialty.tr(), style: theme.fieldLabel),
                      6.h.height,
                      Material(
                        color: theme.cardColor,
                        borderRadius: 12.circular,
                        clipBehavior: Clip.antiAlias,
                        shape: RoundedRectangleBorder(
                          borderRadius: 12.circular,
                          side: BorderSide(color: theme.line),
                        ),
                        child: InkWell(
                          onTap: () async {
                            final picked = await SpecialtySheet.show(context, current: state.specialty);
                            if (picked != null) bloc.add(MemberFormSpecialtyChanged(picked));
                          },
                          child: Container(
                            height: 48.h,
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    state.specialty.isEmpty ? '—' : state.specialty,
                                    style: theme.textStyle.copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: state.specialty.isEmpty ? theme.grayText : theme.text,
                                    ),
                                  ),
                                ),
                                AppIcon(AppIcons.right, size: 18.sp, color: theme.grayText),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      16.h.height,
                      InputBox(
                        controller: _address,
                        title: TrWords.csAddress.tr(),
                        hint: TrWords.csAddressHint.tr(),
                        onChanged: (v) => bloc.add(MemberFormChanged(address: v)),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, bottom),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 10.h,
                  children: [
                    PrimaryButton(
                      text: (editing ? TrWords.csSave : TrWords.csAdd).tr(),
                      height: 52.h,
                      isLoading: busy,
                      onPressed: busy ? null : () => bloc.add(const MemberFormSubmitted()),
                    ),
                    if (editing)
                      PrimaryButton.danger(
                        text: TrWords.csDelete.tr(),
                        icon: AppIcons.trash,
                        height: 52.h,
                        onPressed: busy ? null : () => _confirmDelete(context, bloc, state.seed!.name),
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
