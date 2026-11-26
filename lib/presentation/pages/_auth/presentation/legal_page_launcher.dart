import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:eco_task/constants/app_config.dart';
import 'package:eco_task/constants/constants.dart';
import 'package:eco_task/domain/common/enums/legal_kind.dart';
import 'package:eco_task/domain/common/enums/status_tone.dart';
import 'package:eco_task/presentation/public/toast/toast.dart';

/// Opens the web page of [kind] (terms of use or privacy policy) served by the backend at `<API_HOST>/legal/<kind>/` in
/// the system browser (a new tab on Flutter web). When the page cannot be opened, a top toast says so.
Future<void> openLegalPage(BuildContext context, LegalKind kind) async {
  final uri = Uri.parse('${AppConfig.apiHost}/legal/${kind.name}/');
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (opened || !context.mounted) return;
  showTopToast(
    context,
    icon: AppIcons.alert,
    tone: StatusTone.warn,
    title: TrWords.cLoadFailed.tr(),
    message: TrWords.cLoadFailedDesc.tr(),
  );
}
