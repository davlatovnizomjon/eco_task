import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/company_repository.dart';
import 'package:eco_task/infrastructure/repository/files_repository.dart';
import 'package:eco_task/infrastructure/repository/tasks_repository.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';
import 'package:eco_task/presentation/pages/admin/main/presentation/widgets/admin_bar.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/errors/error_state.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';
import 'package:eco_task/presentation/public/widgets/smart_loading.dart';

import '../bloc/bloc.dart';
import 'widgets/people_field.dart';
import 'widgets/price_field.dart';
import 'widgets/task_files_field.dart';
import 'widgets/when_field.dart';

/// Create (or, with [editId], edit) a task on one page: title, description, photos, address, date and time, price
/// client, employees and the "Yaratish" / "Saqlash" button. Provides [TaskFormBloc] over the app-wide task and files repositories.
class TaskFormScreen extends StatelessWidget {
  /// Id of the task to edit; null creates a new one.
  final String? editId;

  /// True to open the staff sheet as soon as the form shows.
  final bool pickStaff;

  /// Builds the form screen.
  const TaskFormScreen({super.key, this.editId, this.pickStaff = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => TaskFormBloc(
        tasks: RepositoryProvider.of<TasksRepository>(ctx),
        files: RepositoryProvider.of<FilesRepository>(ctx),
        editId: editId,
        // A new task starts in the currency the owner chose in the settings.
        defaultCurrency: RepositoryProvider.of<CompanyRepository>(ctx).cachedSettings?.currency.toLowerCase(),
      )..add(const TaskFormStarted()),
      child: _TaskFormView(pickStaff: pickStaff),
    );
  }
}

/// Shows the skeleton or the error while an edited task loads, then the form; reacts to a saved task.
class _TaskFormView extends StatelessWidget {
  /// True to open the staff sheet as soon as the form shows.
  final bool pickStaff;

  /// Builds the view.
  const _TaskFormView({required this.pickStaff});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TaskFormBloc>();
    final editing = bloc.editId != null;
    return BlocConsumer<TaskFormBloc, TaskFormState>(
      listenWhen: (prev, cur) => cur.response != null || cur.saved,
      listener: (context, state) {
        if (state.response != null) showScreenResponse(context, state.response!);
        if (state.saved) {
          if (!editing) {
            showToast(context, TrWords.admCreatedT.tr(), kind: ToastKind.success);
          }
          context.pop();
        }
      },
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, state) {
        return Scaffold(
          backgroundColor: theme.background,
          body: Column(
            children: [
              AdminBar(
                compact: true,
                title: (editing ? TrWords.admEditTask : TrWords.admNewTask).tr(),
                leading: AdminBarAction(
                  icon: AppIcons.left,
                  glyph: 20,
                  label: MaterialLocalizations.of(context).backButtonTooltip,
                  onTap: () => context.pop(),
                ),
              ),
              Expanded(
                child: state.status.isError
                    ? ErrorState.of(state.failure, onRetry: () => bloc.add(const TaskFormStarted()))
                    : state.status.isLoading || state.status == ScreenStatus.initial
                    ? Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: const SmartLoading(count: 3),
                      )
                    : _FormBody(editing: editing, pickStaff: pickStaff),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The fields. Its text controllers take their first text from the bloc (the loaded task when editing).
class _FormBody extends StatefulWidget {
  /// True when an existing task is edited (the button says "Saqlash").
  final bool editing;

  /// True to open the staff sheet as soon as the form shows.
  final bool pickStaff;

  /// Builds the body.
  const _FormBody({required this.editing, required this.pickStaff});

  @override
  State<_FormBody> createState() => _FormBodyState();
}

/// Owns the text controllers of the form.
class _FormBodyState extends State<_FormBody> {
  /// Title text.
  late final TextEditingController _title;

  /// Description text.
  late final TextEditingController _description;

  /// Address text.
  late final TextEditingController _address;

  /// Price text.
  late final TextEditingController _price;

  @override
  void initState() {
    super.initState();
    if (widget.pickStaff) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) PeopleField.pick(context, clients: false);
      });
    }
    final s = context.read<TaskFormBloc>().state;
    _title = TextEditingController(text: s.title);
    _description = TextEditingController(text: s.description);
    _address = TextEditingController(text: s.address);
    _price = TextEditingController(text: s.reward);
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _address.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<TaskFormBloc>();
    return Column(
      children: [
        // The fields scroll; the save bar stays at the bottom (above the keyboard when it is open).
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 20.h),
            children: [
              const PeopleField(clients: true),
              16.h.height,
              BlocBuilder<TaskFormBloc, TaskFormState>(
                buildWhen: (a, b) => a.visibleTitleError != b.visibleTitleError,
                builder: (context, state) => InputBox(
                  controller: _title,
                  compact: true,
                  title: TrWords.coFTitle.tr(),
                  hint: TrWords.coFTitleHint.tr(),
                  errorText: state.visibleTitleError,
                  onChanged: (v) => bloc.add(TaskFormTitleChanged(v)),
                ),
              ),
              16.h.height,
              InputBox(
                controller: _description,
                compact: true,
                minHeight: 88.h,
                title: TrWords.coFDesc.tr(),
                hint: TrWords.coFDescHint.tr(),
                lines: 3,
                onChanged: (v) => bloc.add(TaskFormDescriptionChanged(v)),
              ),
              16.h.height,
              const TaskFilesField(),
              16.h.height,
              BlocBuilder<TaskFormBloc, TaskFormState>(
                buildWhen: (a, b) => a.visibleAddressError != b.visibleAddressError,
                builder: (context, state) => InputBox(
                  controller: _address,
                  compact: true,
                  minHeight: 48.h,
                  title: TrWords.coFAddr.tr(),
                  hint: TrWords.coFAddrHint.tr(),
                  errorText: state.visibleAddressError,
                  rightGap: 4,
                  rightWidget: Semantics(
                    button: true,
                    label: TrWords.coFMap.tr(),
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        // There is no map picker yet; the button says so instead of doing nothing.
                        onTap: () => showToast(context, TrWords.coFMapSoon.tr()),
                        customBorder: const CircleBorder(),
                        child: SizedBox.square(
                          dimension: 40.w,
                          child: Center(
                            child: AppIcon(AppIcons.pin, size: 22.sp, color: theme.primary),
                          ),
                        ),
                      ),
                    ),
                  ),
                  onChanged: (v) => bloc.add(TaskFormAddressChanged(v)),
                ),
              ),
              16.h.height,
              const WhenField(),
              16.h.height,
              const PeopleField(clients: false),
              16.h.height,
              PriceField(controller: _price),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          // 34 above the screen edge on iOS, as on the board; elsewhere the system navigation bar is added.
          padding: EdgeInsets.fromLTRB(
            16.w,
            12.h,
            16.w,
            34.h + (Theme.of(context).platform == TargetPlatform.iOS ? 0 : MediaQuery.of(context).padding.bottom),
          ),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(top: BorderSide(color: theme.line, width: 0.5)),
          ),
          child: BlocBuilder<TaskFormBloc, TaskFormState>(
            buildWhen: (a, b) => a.sending != b.sending,
            builder: (context, state) => PrimaryButton(
              text: (widget.editing ? TrWords.coFSave : TrWords.admCreate).tr(),
              height: 48.h,
              decoration: BoxDecoration(color: theme.primary, borderRadius: 14.circular),
              isLoading: state.sending,
              onPressed: state.sending ? null : () => bloc.add(const TaskFormSubmitted()),
            ),
          ),
        ),
      ],
    );
  }
}
