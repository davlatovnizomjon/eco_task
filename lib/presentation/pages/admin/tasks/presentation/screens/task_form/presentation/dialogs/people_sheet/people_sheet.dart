import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/screen_status.dart';
import 'package:eco_task/helpers/dialog_helpers.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/dto/models/app_user.dart';
import 'package:eco_task/infrastructure/dto/models/user_ref.dart';
import 'package:eco_task/infrastructure/repository/team_repository.dart';
import 'package:eco_task/presentation/public/button/primary_button.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/presentation/public/widgets/input_box.dart';
import 'package:eco_task/presentation/public/widgets/avatar/user_avatar.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';
import 'package:eco_task/utils/formatters/phone_formatter.dart';

import 'bloc/bloc.dart';

/// "Mijozni tanlang" / "Xodimlarni tanlang": a searchable list with ticks and a "Tanlash" button. Resolves to the
/// picked people, or null when dismissed. Provides [PeopleBloc].
class PeopleSheet extends StatelessWidget {
  /// True to pick one client, false to pick employees.
  final bool clients;

  /// People ticked when the sheet opens; kept in the result even when the search hides them.
  final List<UserRef> initial;

  /// Builds the sheet; use [show].
  const PeopleSheet({super.key, required this.clients, this.initial = const []});

  /// Opens the picker.
  static Future<List<UserRef>?> show(BuildContext context, {required bool clients, List<UserRef> initial = const []}) =>
      showBottomDialog<List<UserRef>>(PeopleSheet(clients: clients, initial: initial), context);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) => PeopleBloc(
        repository: RepositoryProvider.of<TeamRepository>(ctx),
        clients: clients,
        selected: {for (final u in initial) u.id},
      )..add(const PeopleSearched()),
      child: _PeopleView(clients: clients, initial: initial),
    );
  }
}

/// Renders the title, search, rows and buttons.
class _PeopleView extends StatefulWidget {
  /// True when clients are listed.
  final bool clients;

  /// People ticked at opening.
  final List<UserRef> initial;

  /// Builds the view.
  const _PeopleView({required this.clients, required this.initial});

  @override
  State<_PeopleView> createState() => _PeopleViewState();
}

/// Owns the search text and every person seen, so a selection survives a new search.
class _PeopleViewState extends State<_PeopleView> {
  /// Search text.
  final _search = TextEditingController();

  /// Delays the request until typing pauses.
  Timer? _debounce;

  /// Everyone who has been listed or was ticked at opening, by id.
  late final Map<String, UserRef> _known = {for (final u in widget.initial) u.id: u};

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// One person: avatar, name, phone or specialty and the tick.
  Widget _row(BuildContext context, AppUser person, bool selected) => InkWell(
    onTap: () => context.read<PeopleBloc>().add(PeopleToggled(person.id)),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 4.w),
      child: Row(
        children: [
          UserAvatar(person.ref, size: 40.w),
          12.w.width,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textStyle.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  widget.clients ? PhoneFormatter.display(person.phone) : person.specialty,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.cardSubtitle.copyWith(fontSize: 13.sp),
                ),
              ],
            ),
          ),
          AppIcon(selected ? AppIcons.checkc : AppIcons.newIcon, color: selected ? theme.primary : theme.line),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PeopleBloc, PeopleState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<PeopleBloc>();
        for (final u in state.people) {
          _known[u.id] = u.ref;
        }
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                (widget.clients ? TrWords.admPickClient : TrWords.admPickStaff).tr(),
                style: theme.textStyle.copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
              ),
              10.h.height,
              InputBox(
                controller: _search,
                hint: TrWords.admPickSearch.tr(),
                onChanged: (v) {
                  _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 350), () => bloc.add(PeopleSearched(v.trim())));
                },
              ),
              8.h.height,
              Expanded(
                child: state.people.isEmpty
                    ? Center(
                        child: state.status == ScreenStatus.success
                            ? Text(TrWords.admPickEmpty.tr(), style: theme.cardSubtitle)
                            : state.status == ScreenStatus.error
                            ? IconButton(
                                onPressed: () => bloc.add(PeopleSearched(state.search)),
                                icon: AppIcon(AppIcons.refresh, color: theme.primary),
                              )
                            : const CircularProgressIndicator.adaptive(),
                      )
                    : ListView(
                        children: [for (final p in state.people) _row(context, p, state.selected.contains(p.id))],
                      ),
              ),
              if (widget.clients) ...[
                PrimaryButton.unActive(
                  text: TrWords.admNewClient.tr(),
                  icon: AppIcons.plus,
                  height: 48.h,
                  onPressed: () async {
                    await context.push('${Routes.memberForm.path}?client=1');
                    bloc.add(PeopleSearched(_search.text.trim()));
                  },
                ),
                8.h.height,
              ],
              PrimaryButton(
                text: TrWords.admPick.tr(),
                height: 52.h,
                onPressed: () => Navigator.pop(context, [
                  for (final id in state.selected)
                    if (_known[id] != null) _known[id]!,
                ]),
              ),
              8.h.height,
            ],
          ),
        );
      },
    );
  }
}
