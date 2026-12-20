import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/media_picker.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/infrastructure/repository/files_repository.dart';
import 'package:eco_task/infrastructure/repository/session_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/presentation/public/widgets/inner_bar.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';
import 'package:eco_task/presentation/public/widgets/avatar/editable_avatar.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

import '../bloc/bloc.dart';

/// "Profil": the avatar, the name and phone fields and "Saqlash". Opened from the menu; closes itself after saving.
/// Provides [ProfileEditBloc].
class ProfileEditScreen extends StatelessWidget {
  /// Builds the screen.
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => ProfileEditBloc(
        session: RepositoryProvider.of<SessionRepository>(ctx),
        files: RepositoryProvider.of<FilesRepository>(ctx),
      ),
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

  /// Opens the gallery and hands the chosen photo to the bloc; a refused permission opens the error dialog.
  Future<void> _pickPhoto() async {
    final bloc = context.read<ProfileEditBloc>();
    try {
      final photo = await MediaPicker.photo();
      if (photo != null && !bloc.isClosed) bloc.add(ProfileEditPhotoPicked(photo));
    } catch (_) {
      if (mounted) showScreenResponse(context, const UnExpectedErrorResponse());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileEditBloc, ProfileEditState>(
      listenWhen: (prev, cur) => cur.response != null || cur.saved,
      listener: (context, state) {
        if (state.response != null) showScreenResponse(context, state.response!);
        if (state.saved) {
          // The toast lives in the root overlay, so it stays while the page closes.
          showToast(context, TrWords.coPSaved.tr(), kind: ToastKind.success);
          context.pop();
        }
      },
      builder: (context, state) {
        final bloc = context.read<ProfileEditBloc>();
        // Read on every build, so a new photo shows as soon as it is saved.
        final me = RepositoryProvider.of<SessionRepository>(context).user.value!.user;
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              InnerBar(title: TrWords.coPTitle.tr()),
              // The fields cannot be scrolled by hand; a ListView still keeps them from overflowing above the keyboard.
              Expanded(
                child: ListView(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
                  children: [
                    Center(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
                        child: EditableAvatar(
                          // The saved account only: typing changes nothing until "Saqlash" stores it.
                          me.hasName ? me.ref : UserRef(id: me.id, name: '', avatarUrl: me.avatarUrl),
                          label: TrWords.coPPhotoA11y.tr(),
                          uploading: state.uploading,
                          onTap: _pickPhoto,
                        ),
                      ),
                    ),
                    14.h.height,
                    InputBox(
                      controller: _name,
                      title: TrWords.coPName.tr(),
                      hint: TrWords.coPNameExample.tr(),
                      hintColor: theme.grayText.withValues(alpha: 0.55),
                      errorText: state.visibleNameError,
                      onChanged: (v) => bloc.add(ProfileEditNameChanged(v)),
                    ),
                    14.h.height,
                    InputBox(
                      controller: _phone,
                      title: TrWords.coPPhone.tr(),
                      inputType: TextInputType.phone,
                      prefixText: PhoneFormatter.countryPrefix,
                      hint: TrWords.coPPhoneHint.tr(),
                      hintColor: theme.grayText.withValues(alpha: 0.55),
                      inputFormatters: const [LocalPhoneInputFormatter()],
                      errorText: state.visiblePhoneError,
                      onChanged: (v) => bloc.add(ProfileEditPhoneChanged(v)),
                    ),
                  ],
                ),
              ),
              Padding(
                // 32 above the screen edge on iOS (the home indicator fits in that gap) and above the keyboard; elsewhere
                // the system navigation bar is added, or it would cover the button.
                padding: EdgeInsets.fromLTRB(
                  16.w,
                  0,
                  16.w,
                  32.h + (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).padding.bottom),
                ),
                child: PrimaryButton(
                  text: TrWords.coPSave.tr(),
                  height: 52.h,
                  decoration: BoxDecoration(color: theme.primary, borderRadius: 14.circular),
                  textStyle: theme.textStyle.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: theme.onPrimary,
                  ),
                  isLoading: state.status.isLoading,
                  // While saving the button keeps its color and shows only the spinner.
                  showLabelWhileLoading: false,
                  // Disabled (gray) while there is nothing new or something is missing.
                  onPressed: state.status.isLoading || !state.canSave
                      ? null
                      : () => bloc.add(const ProfileEditSubmitted()),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
