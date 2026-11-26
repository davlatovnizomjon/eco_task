import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

import '../bloc/bloc.dart';
import 'widgets/profile_avatar.dart';

/// "Profil": the avatar, the name and phone fields and "Saqlash". Opened from the menu; closes itself after saving.
/// Provides [ProfileEditBloc].
class ProfileEditScreen extends StatelessWidget {
  /// Builds the screen.
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => ProfileEditBloc(session: RepositoryProvider.of<SessionRepository>(ctx)),
      child: const _ProfileEditView(),
    );
  }
}

/// Renders the bar and the form.
class _ProfileEditView extends StatefulWidget {
  /// Builds the view.
  const _ProfileEditView();

  @override
  State<_ProfileEditView> createState() => _ProfileEditViewState();
}

/// Owns the text controllers.
class _ProfileEditViewState extends State<_ProfileEditView> {
  /// Name controller, filled from the bloc's initial state.
  late final _name = TextEditingController(text: context.read<ProfileEditBloc>().state.name);

  /// Phone controller, filled from the bloc's initial state.
  late final _phone = TextEditingController(text: context.read<ProfileEditBloc>().state.phone);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = RepositoryProvider.of<SessionRepository>(context).user.value!.user;
    return BlocConsumer<ProfileEditBloc, ProfileEditState>(
      listenWhen: (prev, cur) => cur.response != null || cur.saved,
      listener: (context, state) {
        if (state.response != null) showScreenResponse(context, state.response!);
        if (state.saved) context.pop();
      },
      builder: (context, state) {
        final bloc = context.read<ProfileEditBloc>();
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(title: TrWords.coPTitle.tr()),
              // The fields scroll; the "Saqlash" button stays at the bottom (above the keyboard when it is open).
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
                  children: [
                    Center(child: ProfileAvatar(me: me)),
                    14.h.height,
                    InputBox(
                      controller: _name,
                      title: TrWords.coPName.tr(),
                      hint: TrWords.coPNameHint.tr(),
                      errorText: state.visibleNameError,
                      onChanged: (v) => bloc.add(ProfileEditNameChanged(v)),
                    ),
                    14.h.height,
                    InputBox(
                      controller: _phone,
                      title: TrWords.coPPhone.tr(),
                      inputType: TextInputType.phone,
                      inputFormatters: const [PhoneInputFormatter()],
                      errorText: state.visiblePhoneError,
                      onChanged: (v) => bloc.add(ProfileEditPhoneChanged(v)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, MediaQuery.of(context).padding.bottom + 16.h),
                child: PrimaryButton(
                  text: TrWords.coPSave.tr(),
                  height: 52.h,
                  isLoading: state.status.isLoading,
                  onPressed: state.status.isLoading ? null : () => bloc.add(const ProfileEditSubmitted()),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
