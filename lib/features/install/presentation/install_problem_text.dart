import 'package:flutter/widgets.dart';

import '../../../core/extensions/l10n.dart';
import 'install_controller.dart';

String installProblemText(BuildContext context, InstallTaskState state) {
  final l10n = context.l10n;
  switch (state.problem) {
    case InstallProblem.noAndroidBuild:
      return l10n.installProblemNoAndroidBuild;
    case InstallProblem.permission:
      return l10n.installProblemPermission;
    case InstallProblem.noCompatibleBuild:
      return l10n.installProblemNoCompatibleBuild;
    case InstallProblem.packageMismatch:
      return l10n.installProblemPackageMismatch;
    case InstallProblem.olderBuild:
      return l10n.installProblemOlderBuild;
    case InstallProblem.signerMismatch:
      return l10n.installProblemSignerMismatch;
    case InstallProblem.timeout:
      return l10n.installProblemTimeout;
    case InstallProblem.connection:
      return l10n.installProblemConnection;
    case InstallProblem.server:
      return l10n.installProblemServer(state.detail ?? '?');
    case InstallProblem.downloadFailed:
      return l10n.installProblemDownloadFailed;
    case InstallProblem.installerRejected:
      return l10n.installProblemInstallerRejected;
    case InstallProblem.uninstallFailed:
      return l10n.installProblemUninstallFailed;
    case InstallProblem.launchFailed:
      return l10n.installProblemLaunchFailed;
    case InstallProblem.noDownload:
      return l10n.installProblemNoDownload;
    case InstallProblem.browserFailed:
      return l10n.installProblemBrowserFailed;
    case null:
      return l10n.installProblemTitle;
  }
}
