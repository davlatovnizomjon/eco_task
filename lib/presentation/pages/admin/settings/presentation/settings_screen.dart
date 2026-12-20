import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/presentation/public/widgets/app_icon.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/helpers/response_helper.dart';
import 'package:eco_task/infrastructure/repository/company_repository.dart';
import 'package:eco_task/presentation/public/widgets/card_widget.dart';
import 'package:eco_task/presentation/public/widgets/eco_switch.dart';
import 'package:eco_task/presentation/public/widgets/header_action.dart';
import 'package:eco_task/presentation/public/widgets/large_title_header.dart';
import 'package:eco_task/presentation/public/widgets/setting_row.dart';
import 'package:eco_task/presentation/routes/entity/routes.dart';

import '../bloc/bloc.dart';

/// Admin settings tab (board 5.1): three cards under small captions. "Foydalanuvchilar" opens the staff and client
/// lists; "Ish jarayoni" holds the announcement, the auto-accept switch and the currency menu; "Kompaniya" opens the
/// three public texts. Provides [SettingsBloc].
class SettingsScreen extends StatelessWidget {
  /// Builds the tab.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (ctx) =>
          SettingsBloc(repository: RepositoryProvider.of<CompanyRepository>(ctx))..add(const SettingsStarted()),
      child: const _SettingsView(),
    );
  }
}

/// Renders the header and the three cards.
class _SettingsView extends StatefulWidget {
  /// Builds the view.
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

/// Keeps the currency row's key, so its menu can open right under it.
class _SettingsViewState extends State<_SettingsView> {
  /// Key of the currency row.
  final _currencyKey = GlobalKey();

  /// Opens the two-item currency menu under the currency row.
  Future<void> _pickCurrency(BuildContext context, String current) async {
    final box = _currencyKey.currentContext!.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero);
    final size = MediaQuery.of(context).size;
    final bloc = context.read<SettingsBloc>();
    final picked = await showMenu<String>(
      context: context,
      color: theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: 14.circular,
        side: BorderSide(color: theme.line),
      ),
      position: RelativeRect.fromLTRB(
        size.width - 180.w - 16.w,
        origin.dy + box.size.height,
        16.w,
        size.height - origin.dy - box.size.height,
      ),
      constraints: BoxConstraints.tightFor(width: 164.w),
      items: [
        for (final (code, label) in [('USD', r'$'), ('UZS', TrWords.coFSum.tr())])
          PopupMenuItem(
            value: code,
            child: Row(
              children: [
                Expanded(
                  child: Text(label, style: theme.textStyle.copyWith(fontWeight: FontWeight.w600)),
                ),
                if (code == current) AppIcon(AppIcons.check, size: 18.sp, color: theme.primary),
              ],
            ),
          ),
      ],
    );
    if (picked != null && picked != current) bloc.add(SettingsCurrencyChanged(picked));
  }

  /// A small caption over a card.
  Widget _caption(String text) => Padding(
    padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 8.h),
    child: Text(
      text,
      style: theme.textStyle.copyWith(fontSize: 13.sp, fontWeight: FontWeight.w600, color: theme.grayText),
    ),
  );

  /// A card holding [rows].
  Widget _card(List<Widget> rows) => CardWidget(
    padding: EdgeInsets.zero,
    decoration: theme.panelDecor,
    child: Column(children: rows),
  );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (prev, cur) => cur.response != null,
      listener: (context, state) => showScreenResponse(context, state.response!),
      builder: (context, state) {
        final bloc = context.read<SettingsBloc>();
        final auto = state.settings?.autoAccept ?? false;
        final currency = state.settings?.currency ?? 'USD';
        return Column(
          children: [
            LargeTitleHeader(
              title: TrWords.csTitle.tr(),
              leading: HeaderAction(icon: AppIcons.left, onTap: () => context.pop()),
            ),
            Expanded(
              child: ListView(
                // A short page does not move at all.
                primary: false,
                padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 24.h + MediaQuery.of(context).padding.bottom),
                children: [
                  _caption(TrWords.csGUsers.tr()),
                  _card([
                    SettingRow(
                      first: true,
                      icon: AppIcons.users,
                      tone: StatusTone.info,
                      title: TrWords.csStaff.tr(),
                      onTap: () => context.push(Routes.team.path),
                    ),
                    SettingRow(
                      icon: AppIcons.user,
                      tone: StatusTone.warn,
                      title: TrWords.csClients.tr(),
                      onTap: () => context.push(Routes.clients.path),
                    ),
                  ]),
                  16.h.height,
                  _caption(TrWords.csGFlow.tr()),
                  _card([
                    SettingRow(
                      first: true,
                      icon: AppIcons.bell,
                      title: TrWords.csAnnounce.tr(),
                      onTap: () => context.push(Routes.announce.path),
                    ),
                    SettingRow(
                      icon: AppIcons.checkc,
                      tone: StatusTone.neutral,
                      title: TrWords.csAuto.tr(),
                      trailing: EcoSwitch(value: auto, onChanged: (v) => bloc.add(SettingsAutoChanged(v))),
                    ),
                    KeyedSubtree(
                      key: _currencyKey,
                      child: SettingRow(
                        icon: AppIcons.wallet,
                        tone: StatusTone.neutral,
                        title: TrWords.csCurrency.tr(),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              currency == 'USD' ? r'$' : TrWords.coFSum.tr(),
                              style: theme.textStyle.copyWith(fontWeight: FontWeight.w600, color: theme.textSecondary),
                            ),
                            8.w.width,
                            AppIcon(AppIcons.right, size: 20.sp, color: theme.grayText),
                          ],
                        ),
                        onTap: () => _pickCurrency(context, currency),
                      ),
                    ),
                  ]),
                  16.h.height,
                  _caption(TrWords.csGCompany.tr()),
                  _card([
                    SettingRow(
                      first: true,
                      icon: AppIcons.info,
                      tone: StatusTone.neutral,
                      title: TrWords.csAbout.tr(),
                      onTap: () => context.push(Routes.companyText.ofKind('about')),
                    ),
                    SettingRow(
                      icon: AppIcons.file,
                      tone: StatusTone.neutral,
                      title: TrWords.csTerms.tr(),
                      onTap: () => context.push(Routes.companyText.ofKind('terms')),
                    ),
                    SettingRow(
                      icon: AppIcons.shield,
                      tone: StatusTone.neutral,
                      title: TrWords.csPrivacy.tr(),
                      onTap: () => context.push(Routes.companyText.ofKind('privacy')),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
