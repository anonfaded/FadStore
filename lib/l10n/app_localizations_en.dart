// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FadStore';

  @override
  String get tagline => 'Privacy today, tomorrow, forever.';

  @override
  String get navStore => 'Store';

  @override
  String get navUpdates => 'Updates';

  @override
  String get navLibrary => 'Library';

  @override
  String get navSettings => 'Settings';

  @override
  String get searchApps => 'Search apps';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get all => 'All';

  @override
  String get allApps => 'All apps';

  @override
  String get searchResults => 'Search results';

  @override
  String get noSearchResults => 'No apps found';

  @override
  String get noSearchResultsBody => 'Try a different name or category.';

  @override
  String appsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps',
      one: '1 app',
    );
    return '$_temp0';
  }

  @override
  String get noAppsMatch => 'No apps match';

  @override
  String get noAppsMatchBody => 'Try another name or category.';

  @override
  String get noAppsInCategory => 'No apps in this category';

  @override
  String get noAppsInCategoryBody => 'Try another category or platform.';

  @override
  String get refreshStore => 'Refresh store';

  @override
  String get offlineStore => 'Couldn\'t refresh — showing saved apps';

  @override
  String get featured => 'Featured';

  @override
  String get maintenanceTitle => 'FadStore is under maintenance';

  @override
  String get maintenanceBody => 'Please check back soon.';

  @override
  String get checkAgain => 'Check again';

  @override
  String get couldNotLoadStore => 'Could not load the store';

  @override
  String get tryAgain => 'Try again';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get backToStore => 'Back to store';

  @override
  String get back => 'Back';

  @override
  String get appDetails => 'App details';

  @override
  String get appNotFound => 'App not found';

  @override
  String get appNotFoundBody => 'This app is no longer available.';

  @override
  String get version => 'Version';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get size => 'Size';

  @override
  String get updated => 'Updated';

  @override
  String get minAndroid => 'Min Android';

  @override
  String apiLevel(int api) {
    return 'API $api';
  }

  @override
  String get screenshots => 'Screenshots';

  @override
  String get viewImage => 'View image';

  @override
  String get previousImage => 'Previous image';

  @override
  String get nextImage => 'Next image';

  @override
  String get aboutThisApp => 'About this app';

  @override
  String get whatsNew => 'What’s new';

  @override
  String get features => 'Features';

  @override
  String get downloads => 'Downloads';

  @override
  String get download => 'Download';

  @override
  String get permissions => 'Permissions';

  @override
  String permissionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count declared permissions',
      one: '1 declared permission',
    );
    return '$_temp0';
  }

  @override
  String get developer => 'Developer';

  @override
  String get website => 'Website';

  @override
  String get email => 'Email';

  @override
  String get privacy => 'Privacy';

  @override
  String get terms => 'Terms';

  @override
  String get source => 'Source';

  @override
  String get ratingsReviews => 'Ratings & reviews';

  @override
  String get noRatingsYet => 'No ratings yet';

  @override
  String get reviewsComingSoon => 'Reviews are coming soon';

  @override
  String get reviewsComingSoonBody =>
      'Ratings and reviews will be available once accounts and the backend are in place.';

  @override
  String get close => 'Close';

  @override
  String screenshotCounter(int current, int total) {
    return '$current / $total';
  }

  @override
  String get unavailable => 'Unavailable';

  @override
  String get viewOnWeb => 'View on web';

  @override
  String get verifying => 'Verifying';

  @override
  String get installing => 'Installing';

  @override
  String get retry => 'Retry';

  @override
  String get open => 'Open';

  @override
  String get update => 'Update';

  @override
  String get install => 'Install';

  @override
  String get downloading => 'Downloading';

  @override
  String get installProblemTitle => 'Install failed';

  @override
  String get installProblemNoAndroidBuild =>
      'No Android build is available for this app.';

  @override
  String get installProblemPermission =>
      'Allow installs from FadStore, then try again.';

  @override
  String get installProblemNoCompatibleBuild =>
      'No compatible build was found for this device.';

  @override
  String get installProblemPackageMismatch =>
      'The downloaded file does not match this app.';

  @override
  String get installProblemOlderBuild =>
      'The downloaded build is older than the store version.';

  @override
  String get installProblemSignerMismatch =>
      'The downloaded build is signed with an unexpected certificate.';

  @override
  String get installProblemTimeout => 'The download timed out. Try again.';

  @override
  String get installProblemConnection => 'Could not reach the download server.';

  @override
  String installProblemServer(String status) {
    return 'The download server returned $status.';
  }

  @override
  String get installProblemDownloadFailed => 'The download failed.';

  @override
  String get installProblemInstallerRejected =>
      'The installer rejected the APK.';

  @override
  String get installProblemUninstallFailed => 'Could not uninstall the app.';

  @override
  String get installProblemLaunchFailed => 'Could not open the app.';

  @override
  String get installProblemNoDownload =>
      'No download is available for this app.';

  @override
  String get installProblemBrowserFailed =>
      'Could not open the download in the browser.';

  @override
  String get updatesAndroidOnly => 'Updates are Android-only';

  @override
  String get updatesAndroidOnlyBody =>
      'Installed apps are managed by the Android client. On the web, download the latest build from an app page.';

  @override
  String get updatesTitle => 'Updates';

  @override
  String get noNewerBuilds => 'No newer builds are available.';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps can be updated.',
      one: '1 app can be updated.',
    );
    return '$_temp0';
  }

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get allAppsUpToDate => 'All apps are up to date';

  @override
  String get newReleasesHere => 'New releases will appear here.';

  @override
  String get browseStore => 'Browse the store';

  @override
  String get installed => 'Installed';

  @override
  String installedVersionLabel(String version) {
    return 'Installed $version';
  }

  @override
  String installedToLatest(String installed, String latest) {
    return '$installed → $latest';
  }

  @override
  String get libraryTitle => 'Library';

  @override
  String get librarySubtitle => 'Apps installed from the store.';

  @override
  String get couldNotReadInstalledApps => 'Could not read installed apps.';

  @override
  String get libraryAndroidOnly => 'Library lives in the Android app';

  @override
  String get libraryAndroidOnlyBody =>
      'Install, open and remove apps from the Android client. The web store is for browsing and downloads.';

  @override
  String get refreshInstalled => 'Refresh installed apps';

  @override
  String get noInstalledApps => 'No installed apps';

  @override
  String get noInstalledAppsBody =>
      'Apps you install from FadStore appear here with open and uninstall actions.';

  @override
  String get uninstall => 'Uninstall';

  @override
  String uninstallTitle(String app) {
    return 'Uninstall $app?';
  }

  @override
  String get uninstallBody =>
      'The app and its data will be removed from this device.';

  @override
  String get cancel => 'Cancel';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountSubtitle => 'Your FadSec ID and app settings.';

  @override
  String get accountCardTitle => 'FadSec ID';

  @override
  String get accountCardBody => 'Sign in and leave reviews. Coming soon.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Store, appearance and diagnostics.';

  @override
  String get appearance => 'Appearance';

  @override
  String get theme => 'Theme';

  @override
  String get dark => 'Dark';

  @override
  String get light => 'Light';

  @override
  String get system => 'System';

  @override
  String get communitySupport => 'Community & support';

  @override
  String get discord => 'Discord';

  @override
  String get discordBody => 'Join the community for help and release news.';

  @override
  String get supportOnPatreon => 'Support the project';

  @override
  String get patreonSupportBody => 'General donations and memberships.';

  @override
  String get fadcamPro => 'FadCam Pro';

  @override
  String get fadcamProStoreBody =>
      'FadCam Pro management and downloads are coming to FadStore. Until then, get it from the Patreon shop.';

  @override
  String get openPatreonShop => 'Open Patreon shop';

  @override
  String get openDiscordTitle => 'Open Discord?';

  @override
  String get openPatreonTitle => 'Open Patreon?';

  @override
  String get openFadcamProTitle => 'Open the FadCam Pro shop?';

  @override
  String getAppOnAndroid(String app) {
    return 'Get $app on Android';
  }

  @override
  String get scanToInstall =>
      'Scan with your phone camera, or download the APK below.';

  @override
  String get store => 'Store';

  @override
  String get lastUpdated => 'Last updated';

  @override
  String get notLoadedYet => 'Not loaded yet';

  @override
  String get fetchLatestManifest => 'Fetch the latest manifest.';

  @override
  String get clearSavedStore => 'Clear saved store';

  @override
  String get clearSavedStoreBody =>
      'Removes the saved copy. The next load downloads the store again.';

  @override
  String get installation => 'Installation';

  @override
  String get unknownAppSources => 'Unknown app sources';

  @override
  String get unknownAppSourcesBody =>
      'Android needs permission to install APKs from FadStore.';

  @override
  String get openAction => 'Open';

  @override
  String get desktopDownloads => 'Desktop downloads';

  @override
  String get desktopDownloadsBody =>
      'Download builds from an app page. Installation is handled by your operating system.';

  @override
  String get apkVerification => 'APK verification';

  @override
  String get apkVerificationBody =>
      'Downloads are checked against the manifest SHA-256 and the pinned signing certificate before install.';

  @override
  String get about => 'About';

  @override
  String get sourceCode => 'Source code';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get license => 'License';

  @override
  String get gplLicense => 'GNU General Public License v3.0';

  @override
  String get clearStoreTitle => 'Clear saved store?';

  @override
  String get clearStoreBody =>
      'The saved copy will be removed and downloaded again.';

  @override
  String get clear => 'Clear';

  @override
  String get storeReloaded => 'Store reloaded.';

  @override
  String get platformAndroid => 'Android';

  @override
  String get platformIos => 'iOS';

  @override
  String get platformWindows => 'Windows';

  @override
  String get platformLinux => 'Linux';

  @override
  String get platformMacos => 'macOS';

  @override
  String get platformWeb => 'Web';

  @override
  String get getForIos => 'Get for iOS';

  @override
  String get get => 'Get';

  @override
  String get view => 'View';

  @override
  String get notAvailableShort => '—';

  @override
  String get notAvailableForPlatform => 'Not available for this platform';

  @override
  String get downloadApk => 'Download APK';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get availableOn => 'Available on';

  @override
  String get desktopBuild => 'Desktop build';

  @override
  String get androidBuild => 'Android build';

  @override
  String get iosBuild => 'iOS app';

  @override
  String get openOnWeb => 'Open on web';

  @override
  String get androidDownloadNote =>
      'Android only. Allow installs from unknown sources after downloading.';

  @override
  String get allPlatforms => 'All platforms';

  @override
  String get platformFilterDesktop => 'Desktop';

  @override
  String get otherDownloads => 'Other platforms';

  @override
  String get viewInStore => 'View in store';

  @override
  String get unknownValue => 'Unknown';

  @override
  String get notAvailable => 'Not available';

  @override
  String get storeSectionApps => 'Apps';

  @override
  String get refresh => 'Refresh';

  @override
  String get viewApp => 'View app';

  @override
  String get appCountLabel => 'app';

  @override
  String get appsCountLabel => 'apps';

  @override
  String get installSectionTitle => 'Install';

  @override
  String get downloadSectionTitle => 'Download';

  @override
  String get openSettings => 'Open settings';

  @override
  String get leavingAppBody =>
      'You are about to open this link outside FadStore.';

  @override
  String get emailLinkBody => 'This opens your email app.';

  @override
  String get downloadLinkBody => 'This opens the download in your browser.';

  @override
  String get openLink => 'Open';

  @override
  String get copyLink => 'Copy';

  @override
  String get linkCopied => 'Link copied.';

  @override
  String get couldNotOpenLink => 'Could not open the link.';

  @override
  String openDownloadTitle(String app) {
    return 'Download $app?';
  }

  @override
  String get openIosTitle => 'Open the iOS listing?';

  @override
  String get openWebsiteTitle => 'Open website?';

  @override
  String get openSourceTitle => 'Open source repository?';

  @override
  String get openPrivacyTitle => 'Open privacy policy?';

  @override
  String get openTermsTitle => 'Open terms of service?';

  @override
  String get openEmailTitle => 'Send an email?';

  @override
  String get openIssueTitle => 'Open the issue tracker?';

  @override
  String get openStorePageTitle => 'Open this app on the web?';

  @override
  String get teaserTitle => 'FadStore for web';

  @override
  String get teaserBody =>
      'The full store is almost ready. Browse every FadSec Lab app, install on Android, and download for your computer.';

  @override
  String get teaserComingSoon => 'Coming soon.';

  @override
  String get teaserNotice => 'Web preview. The full store is coming soon.';

  @override
  String get teaserLabel => 'PREVIEW';

  @override
  String get webConsentPrefix => 'By using this website, you agree to our';

  @override
  String get exitConfirm => 'Press back again to exit.';

  @override
  String get webConsentGotIt => 'Got it';

  @override
  String get footerExplore => 'Explore';

  @override
  String get footerProject => 'Project';

  @override
  String get footerLegal => 'Legal';

  @override
  String get footerContact => 'Contact';

  @override
  String get footerBlurb => 'FadSec Lab apps, in one place.';

  @override
  String get footerCopyright => '© 2024–2026 FadSec Lab.';

  @override
  String get footerLicenseNotice => 'FadStore is free software under';

  @override
  String get gplShort => 'GPL-3.0';

  @override
  String get getAppTitle => 'Get FadStore on Android';

  @override
  String get getAppBody =>
      'Install the FadStore app for one-tap installs and update checks.';

  @override
  String get getAppShort => 'Get app';

  @override
  String get getAppCardTitle => 'FadStore for Android';

  @override
  String get downloadApp => 'Download app';

  @override
  String get copyDownloadLink => 'Copy download link';

  @override
  String get scanQr => 'Scan with your phone camera';

  @override
  String get androidApp => 'Android app';

  @override
  String get storeIntro => 'Apps from FadSec Lab, built for privacy.';

  @override
  String forPlatform(String platform) {
    return 'for $platform';
  }

  @override
  String get browse => 'Browse';

  @override
  String get categories => 'Categories';

  @override
  String get openMenu => 'Open menu';

  @override
  String get onboardingNext => 'Continue';

  @override
  String get onboardingStart => 'Start browsing';

  @override
  String onboardingStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingTitleOne => 'Every FadSec Lab app\nyou love.';

  @override
  String get onboardingBodyOne =>
      'Browse, install, and update them in one place.';

  @override
  String get onboardingBodyOneWeb => 'Browse and download the apps you love.';

  @override
  String get onboardingTitleTwo => 'Privacy by design.';

  @override
  String get onboardingBodyTwo => 'No tracking. No ads. Open source.';

  @override
  String get onboardingTitleThree => 'Finish setup.';

  @override
  String get onboardingBodyThree =>
      'Allow app installs and download notifications.';

  @override
  String get onboardingBodyInstallOnly => 'Allow app installs to finish.';

  @override
  String get onboardingBodyNotificationsOnly =>
      'Allow download notifications to finish.';

  @override
  String get onboardingTitleReady => 'You\'re all set.';

  @override
  String get onboardingBodyThreeReady =>
      'App installs and download notifications are granted.';

  @override
  String get onboardingTitleWeb => 'You\'re all set.';

  @override
  String get onboardingBodyWeb =>
      'Downloads open in your browser. No setup needed.';

  @override
  String get onboardingNoTrackers => 'No trackers';

  @override
  String get onboardingNoDataSharing => 'No data sharing';

  @override
  String get onboardingNoAds => 'No ads';

  @override
  String get onboardingAgree => 'I agree to the';

  @override
  String get onboardingAnd => 'and';

  @override
  String get onboardingPrivacyPolicy => 'Privacy Policy';

  @override
  String get onboardingTermsOfService => 'Terms of Service';

  @override
  String get onboardingNotifications => 'Download notifications';

  @override
  String get onboardingNotificationsBody =>
      'Shows progress while an app downloads.';

  @override
  String get onboardingInstalls => 'Install apps';

  @override
  String get onboardingInstallsBody => 'Allow FadStore to install apps.';

  @override
  String get onboardingGranted => 'Granted';

  @override
  String get onboardingAllow => 'Allow';

  @override
  String get onboardingOpenSettings => 'Open settings';

  @override
  String get showOnboarding => 'Replay intro';
}
