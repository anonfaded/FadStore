import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'FadStore'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Privacy today, tomorrow, forever.'**
  String get tagline;

  /// No description provided for @navStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get navStore;

  /// No description provided for @navUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get navUpdates;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @searchApps.
  ///
  /// In en, this message translates to:
  /// **'Search apps'**
  String get searchApps;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allApps.
  ///
  /// In en, this message translates to:
  /// **'All apps'**
  String get allApps;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get searchResults;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No apps found'**
  String get noSearchResults;

  /// No description provided for @noSearchResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different name or category.'**
  String get noSearchResultsBody;

  /// No description provided for @appsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app} other{{count} apps}}'**
  String appsCount(int count);

  /// No description provided for @noAppsMatch.
  ///
  /// In en, this message translates to:
  /// **'No apps match'**
  String get noAppsMatch;

  /// No description provided for @noAppsMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Try another name or category.'**
  String get noAppsMatchBody;

  /// No description provided for @noAppsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No apps in this category'**
  String get noAppsInCategory;

  /// No description provided for @noAppsInCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Try another category or platform.'**
  String get noAppsInCategoryBody;

  /// No description provided for @refreshStore.
  ///
  /// In en, this message translates to:
  /// **'Refresh store'**
  String get refreshStore;

  /// No description provided for @offlineStore.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh — showing saved apps'**
  String get offlineStore;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featured;

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'FadStore is under maintenance'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceBody.
  ///
  /// In en, this message translates to:
  /// **'Please check back soon.'**
  String get maintenanceBody;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @couldNotLoadStore.
  ///
  /// In en, this message translates to:
  /// **'Could not load the store'**
  String get couldNotLoadStore;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @backToStore.
  ///
  /// In en, this message translates to:
  /// **'Back to store'**
  String get backToStore;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @appDetails.
  ///
  /// In en, this message translates to:
  /// **'App details'**
  String get appDetails;

  /// No description provided for @appNotFound.
  ///
  /// In en, this message translates to:
  /// **'App not found'**
  String get appNotFound;

  /// No description provided for @appNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This app is no longer available.'**
  String get appNotFoundBody;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @updated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get updated;

  /// No description provided for @minAndroid.
  ///
  /// In en, this message translates to:
  /// **'Min Android'**
  String get minAndroid;

  /// No description provided for @apiLevel.
  ///
  /// In en, this message translates to:
  /// **'API {api}'**
  String apiLevel(int api);

  /// No description provided for @screenshots.
  ///
  /// In en, this message translates to:
  /// **'Screenshots'**
  String get screenshots;

  /// No description provided for @viewImage.
  ///
  /// In en, this message translates to:
  /// **'View image'**
  String get viewImage;

  /// No description provided for @previousImage.
  ///
  /// In en, this message translates to:
  /// **'Previous image'**
  String get previousImage;

  /// No description provided for @nextImage.
  ///
  /// In en, this message translates to:
  /// **'Next image'**
  String get nextImage;

  /// No description provided for @aboutThisApp.
  ///
  /// In en, this message translates to:
  /// **'About this app'**
  String get aboutThisApp;

  /// No description provided for @whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What’s new'**
  String get whatsNew;

  /// No description provided for @features.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get features;

  /// No description provided for @downloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get downloads;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissions;

  /// No description provided for @permissionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 declared permission} other{{count} declared permissions}}'**
  String permissionsCount(int count);

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @ratingsReviews.
  ///
  /// In en, this message translates to:
  /// **'Ratings & reviews'**
  String get ratingsReviews;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingsYet;

  /// No description provided for @reviewsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Reviews are coming soon'**
  String get reviewsComingSoon;

  /// No description provided for @reviewsComingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Ratings and reviews will be available once accounts and the backend are in place.'**
  String get reviewsComingSoonBody;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @screenshotCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String screenshotCounter(int current, int total);

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get unavailable;

  /// No description provided for @viewOnWeb.
  ///
  /// In en, this message translates to:
  /// **'View on web'**
  String get viewOnWeb;

  /// No description provided for @verifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying'**
  String get verifying;

  /// No description provided for @installing.
  ///
  /// In en, this message translates to:
  /// **'Installing'**
  String get installing;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @install.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get install;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get downloading;

  /// No description provided for @installProblemTitle.
  ///
  /// In en, this message translates to:
  /// **'Install failed'**
  String get installProblemTitle;

  /// No description provided for @installProblemNoAndroidBuild.
  ///
  /// In en, this message translates to:
  /// **'No Android build is available for this app.'**
  String get installProblemNoAndroidBuild;

  /// No description provided for @installProblemPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow installs from FadStore, then try again.'**
  String get installProblemPermission;

  /// No description provided for @installProblemNoCompatibleBuild.
  ///
  /// In en, this message translates to:
  /// **'No compatible build was found for this device.'**
  String get installProblemNoCompatibleBuild;

  /// No description provided for @installProblemPackageMismatch.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file does not match this app.'**
  String get installProblemPackageMismatch;

  /// No description provided for @installProblemOlderBuild.
  ///
  /// In en, this message translates to:
  /// **'The downloaded build is older than the store version.'**
  String get installProblemOlderBuild;

  /// No description provided for @installProblemSignerMismatch.
  ///
  /// In en, this message translates to:
  /// **'The downloaded build is signed with an unexpected certificate.'**
  String get installProblemSignerMismatch;

  /// No description provided for @installProblemTimeout.
  ///
  /// In en, this message translates to:
  /// **'The download timed out. Try again.'**
  String get installProblemTimeout;

  /// No description provided for @installProblemConnection.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the download server.'**
  String get installProblemConnection;

  /// No description provided for @installProblemServer.
  ///
  /// In en, this message translates to:
  /// **'The download server returned {status}.'**
  String installProblemServer(String status);

  /// No description provided for @installProblemDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The download failed.'**
  String get installProblemDownloadFailed;

  /// No description provided for @installProblemInstallerRejected.
  ///
  /// In en, this message translates to:
  /// **'The installer rejected the APK.'**
  String get installProblemInstallerRejected;

  /// No description provided for @installProblemUninstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not uninstall the app.'**
  String get installProblemUninstallFailed;

  /// No description provided for @installProblemLaunchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the app.'**
  String get installProblemLaunchFailed;

  /// No description provided for @installProblemNoDownload.
  ///
  /// In en, this message translates to:
  /// **'No download is available for this app.'**
  String get installProblemNoDownload;

  /// No description provided for @installProblemBrowserFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the download in the browser.'**
  String get installProblemBrowserFailed;

  /// No description provided for @updatesAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'Updates are Android-only'**
  String get updatesAndroidOnly;

  /// No description provided for @updatesAndroidOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Installed apps are managed by the Android client. On the web, download the latest build from an app page.'**
  String get updatesAndroidOnlyBody;

  /// No description provided for @updatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updatesTitle;

  /// No description provided for @noNewerBuilds.
  ///
  /// In en, this message translates to:
  /// **'No newer builds are available.'**
  String get noNewerBuilds;

  /// No description provided for @updatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app can be updated.} other{{count} apps can be updated.}}'**
  String updatesAvailable(int count);

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @allAppsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'All apps are up to date'**
  String get allAppsUpToDate;

  /// No description provided for @newReleasesHere.
  ///
  /// In en, this message translates to:
  /// **'New releases will appear here.'**
  String get newReleasesHere;

  /// No description provided for @browseStore.
  ///
  /// In en, this message translates to:
  /// **'Browse the store'**
  String get browseStore;

  /// No description provided for @installed.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get installed;

  /// No description provided for @installedVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Installed {version}'**
  String installedVersionLabel(String version);

  /// No description provided for @installedToLatest.
  ///
  /// In en, this message translates to:
  /// **'{installed} → {latest}'**
  String installedToLatest(String installed, String latest);

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @librarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Apps installed from the store.'**
  String get librarySubtitle;

  /// No description provided for @couldNotReadInstalledApps.
  ///
  /// In en, this message translates to:
  /// **'Could not read installed apps.'**
  String get couldNotReadInstalledApps;

  /// No description provided for @libraryAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'Library lives in the Android app'**
  String get libraryAndroidOnly;

  /// No description provided for @libraryAndroidOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Install, open and remove apps from the Android client. The web store is for browsing and downloads.'**
  String get libraryAndroidOnlyBody;

  /// No description provided for @refreshInstalled.
  ///
  /// In en, this message translates to:
  /// **'Refresh installed apps'**
  String get refreshInstalled;

  /// No description provided for @noInstalledApps.
  ///
  /// In en, this message translates to:
  /// **'No installed apps'**
  String get noInstalledApps;

  /// No description provided for @noInstalledAppsBody.
  ///
  /// In en, this message translates to:
  /// **'Apps you install from FadStore appear here with open and uninstall actions.'**
  String get noInstalledAppsBody;

  /// No description provided for @uninstall.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstall;

  /// No description provided for @uninstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Uninstall {app}?'**
  String uninstallTitle(String app);

  /// No description provided for @uninstallBody.
  ///
  /// In en, this message translates to:
  /// **'The app and its data will be removed from this device.'**
  String get uninstallBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your FadSec ID and app settings.'**
  String get accountSubtitle;

  /// No description provided for @accountCardTitle.
  ///
  /// In en, this message translates to:
  /// **'FadSec ID'**
  String get accountCardTitle;

  /// No description provided for @accountCardBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in and leave reviews. Coming soon.'**
  String get accountCardBody;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Store, appearance and diagnostics.'**
  String get settingsSubtitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @communitySupport.
  ///
  /// In en, this message translates to:
  /// **'Community & support'**
  String get communitySupport;

  /// No description provided for @discord.
  ///
  /// In en, this message translates to:
  /// **'Discord'**
  String get discord;

  /// No description provided for @discordBody.
  ///
  /// In en, this message translates to:
  /// **'Join the community for help and release news.'**
  String get discordBody;

  /// No description provided for @supportOnPatreon.
  ///
  /// In en, this message translates to:
  /// **'Support the project'**
  String get supportOnPatreon;

  /// No description provided for @patreonSupportBody.
  ///
  /// In en, this message translates to:
  /// **'General donations and memberships.'**
  String get patreonSupportBody;

  /// No description provided for @fadcamPro.
  ///
  /// In en, this message translates to:
  /// **'FadCam Pro'**
  String get fadcamPro;

  /// No description provided for @fadcamProStoreBody.
  ///
  /// In en, this message translates to:
  /// **'FadCam Pro management and downloads are coming to FadStore. Until then, get it from the Patreon shop.'**
  String get fadcamProStoreBody;

  /// No description provided for @openPatreonShop.
  ///
  /// In en, this message translates to:
  /// **'Open Patreon shop'**
  String get openPatreonShop;

  /// No description provided for @openDiscordTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Discord?'**
  String get openDiscordTitle;

  /// No description provided for @openPatreonTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Patreon?'**
  String get openPatreonTitle;

  /// No description provided for @openFadcamProTitle.
  ///
  /// In en, this message translates to:
  /// **'Open the FadCam Pro shop?'**
  String get openFadcamProTitle;

  /// No description provided for @getAppOnAndroid.
  ///
  /// In en, this message translates to:
  /// **'Get {app} on Android'**
  String getAppOnAndroid(String app);

  /// No description provided for @scanToInstall.
  ///
  /// In en, this message translates to:
  /// **'Scan with your phone camera, or download the APK below.'**
  String get scanToInstall;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @lastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get lastUpdated;

  /// No description provided for @notLoadedYet.
  ///
  /// In en, this message translates to:
  /// **'Not loaded yet'**
  String get notLoadedYet;

  /// No description provided for @fetchLatestManifest.
  ///
  /// In en, this message translates to:
  /// **'Fetch the latest manifest.'**
  String get fetchLatestManifest;

  /// No description provided for @clearSavedStore.
  ///
  /// In en, this message translates to:
  /// **'Clear saved store'**
  String get clearSavedStore;

  /// No description provided for @clearSavedStoreBody.
  ///
  /// In en, this message translates to:
  /// **'Removes the saved copy. The next load downloads the store again.'**
  String get clearSavedStoreBody;

  /// No description provided for @installation.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get installation;

  /// No description provided for @unknownAppSources.
  ///
  /// In en, this message translates to:
  /// **'Unknown app sources'**
  String get unknownAppSources;

  /// No description provided for @unknownAppSourcesBody.
  ///
  /// In en, this message translates to:
  /// **'Android needs permission to install APKs from FadStore.'**
  String get unknownAppSourcesBody;

  /// No description provided for @openAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openAction;

  /// No description provided for @desktopDownloads.
  ///
  /// In en, this message translates to:
  /// **'Desktop downloads'**
  String get desktopDownloads;

  /// No description provided for @desktopDownloadsBody.
  ///
  /// In en, this message translates to:
  /// **'Download builds from an app page. Installation is handled by your operating system.'**
  String get desktopDownloadsBody;

  /// No description provided for @apkVerification.
  ///
  /// In en, this message translates to:
  /// **'APK verification'**
  String get apkVerification;

  /// No description provided for @apkVerificationBody.
  ///
  /// In en, this message translates to:
  /// **'Downloads are checked against the manifest SHA-256 and the pinned signing certificate before install.'**
  String get apkVerificationBody;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get sourceCode;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get reportIssue;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @gplLicense.
  ///
  /// In en, this message translates to:
  /// **'GNU General Public License v3.0'**
  String get gplLicense;

  /// No description provided for @clearStoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear saved store?'**
  String get clearStoreTitle;

  /// No description provided for @clearStoreBody.
  ///
  /// In en, this message translates to:
  /// **'The saved copy will be removed and downloaded again.'**
  String get clearStoreBody;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @storeReloaded.
  ///
  /// In en, this message translates to:
  /// **'Store reloaded.'**
  String get storeReloaded;

  /// No description provided for @platformAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get platformAndroid;

  /// No description provided for @platformIos.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get platformIos;

  /// No description provided for @platformWindows.
  ///
  /// In en, this message translates to:
  /// **'Windows'**
  String get platformWindows;

  /// No description provided for @platformLinux.
  ///
  /// In en, this message translates to:
  /// **'Linux'**
  String get platformLinux;

  /// No description provided for @platformMacos.
  ///
  /// In en, this message translates to:
  /// **'macOS'**
  String get platformMacos;

  /// No description provided for @platformWeb.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get platformWeb;

  /// No description provided for @getForIos.
  ///
  /// In en, this message translates to:
  /// **'Get for iOS'**
  String get getForIos;

  /// No description provided for @get.
  ///
  /// In en, this message translates to:
  /// **'Get'**
  String get get;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @notAvailableShort.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get notAvailableShort;

  /// No description provided for @notAvailableForPlatform.
  ///
  /// In en, this message translates to:
  /// **'Not available for this platform'**
  String get notAvailableForPlatform;

  /// No description provided for @downloadApk.
  ///
  /// In en, this message translates to:
  /// **'Download APK'**
  String get downloadApk;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @availableOn.
  ///
  /// In en, this message translates to:
  /// **'Available on'**
  String get availableOn;

  /// No description provided for @desktopBuild.
  ///
  /// In en, this message translates to:
  /// **'Desktop build'**
  String get desktopBuild;

  /// No description provided for @androidBuild.
  ///
  /// In en, this message translates to:
  /// **'Android build'**
  String get androidBuild;

  /// No description provided for @iosBuild.
  ///
  /// In en, this message translates to:
  /// **'iOS app'**
  String get iosBuild;

  /// No description provided for @openOnWeb.
  ///
  /// In en, this message translates to:
  /// **'Open on web'**
  String get openOnWeb;

  /// No description provided for @androidDownloadNote.
  ///
  /// In en, this message translates to:
  /// **'Android only. Allow installs from unknown sources after downloading.'**
  String get androidDownloadNote;

  /// No description provided for @allPlatforms.
  ///
  /// In en, this message translates to:
  /// **'All platforms'**
  String get allPlatforms;

  /// No description provided for @platformFilterDesktop.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get platformFilterDesktop;

  /// No description provided for @otherDownloads.
  ///
  /// In en, this message translates to:
  /// **'Other platforms'**
  String get otherDownloads;

  /// No description provided for @viewInStore.
  ///
  /// In en, this message translates to:
  /// **'View in store'**
  String get viewInStore;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownValue;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get notAvailable;

  /// No description provided for @storeSectionApps.
  ///
  /// In en, this message translates to:
  /// **'Apps'**
  String get storeSectionApps;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @viewApp.
  ///
  /// In en, this message translates to:
  /// **'View app'**
  String get viewApp;

  /// No description provided for @appCountLabel.
  ///
  /// In en, this message translates to:
  /// **'app'**
  String get appCountLabel;

  /// No description provided for @appsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'apps'**
  String get appsCountLabel;

  /// No description provided for @installSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get installSectionTitle;

  /// No description provided for @downloadSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadSectionTitle;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @leavingAppBody.
  ///
  /// In en, this message translates to:
  /// **'You are about to open this link outside FadStore.'**
  String get leavingAppBody;

  /// No description provided for @emailLinkBody.
  ///
  /// In en, this message translates to:
  /// **'This opens your email app.'**
  String get emailLinkBody;

  /// No description provided for @downloadLinkBody.
  ///
  /// In en, this message translates to:
  /// **'This opens the download in your browser.'**
  String get downloadLinkBody;

  /// No description provided for @openLink.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openLink;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get linkCopied;

  /// No description provided for @couldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get couldNotOpenLink;

  /// No description provided for @openDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download {app}?'**
  String openDownloadTitle(String app);

  /// No description provided for @openIosTitle.
  ///
  /// In en, this message translates to:
  /// **'Open the iOS listing?'**
  String get openIosTitle;

  /// No description provided for @openWebsiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Open website?'**
  String get openWebsiteTitle;

  /// No description provided for @openSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Open source repository?'**
  String get openSourceTitle;

  /// No description provided for @openPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Open privacy policy?'**
  String get openPrivacyTitle;

  /// No description provided for @openTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Open terms of service?'**
  String get openTermsTitle;

  /// No description provided for @openEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Send an email?'**
  String get openEmailTitle;

  /// No description provided for @openIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Open the issue tracker?'**
  String get openIssueTitle;

  /// No description provided for @openStorePageTitle.
  ///
  /// In en, this message translates to:
  /// **'Open this app on the web?'**
  String get openStorePageTitle;

  /// No description provided for @teaserTitle.
  ///
  /// In en, this message translates to:
  /// **'FadStore for web'**
  String get teaserTitle;

  /// No description provided for @teaserBody.
  ///
  /// In en, this message translates to:
  /// **'The full store is almost ready. Browse every FadSec Lab app, install on Android, and download for your computer.'**
  String get teaserBody;

  /// No description provided for @teaserComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon.'**
  String get teaserComingSoon;

  /// No description provided for @teaserNotice.
  ///
  /// In en, this message translates to:
  /// **'Web preview. The full store is coming soon.'**
  String get teaserNotice;

  /// No description provided for @teaserLabel.
  ///
  /// In en, this message translates to:
  /// **'PREVIEW'**
  String get teaserLabel;

  /// No description provided for @webConsentPrefix.
  ///
  /// In en, this message translates to:
  /// **'By using this website, you agree to our'**
  String get webConsentPrefix;

  /// No description provided for @exitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit.'**
  String get exitConfirm;

  /// No description provided for @webConsentGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get webConsentGotIt;

  /// No description provided for @footerExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get footerExplore;

  /// No description provided for @footerProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get footerProject;

  /// No description provided for @footerLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get footerLegal;

  /// No description provided for @footerContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get footerContact;

  /// No description provided for @footerBlurb.
  ///
  /// In en, this message translates to:
  /// **'FadSec Lab apps, in one place.'**
  String get footerBlurb;

  /// No description provided for @footerCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2024–2026 FadSec Lab.'**
  String get footerCopyright;

  /// No description provided for @footerLicenseNotice.
  ///
  /// In en, this message translates to:
  /// **'FadStore is free software under'**
  String get footerLicenseNotice;

  /// No description provided for @gplShort.
  ///
  /// In en, this message translates to:
  /// **'GPL-3.0'**
  String get gplShort;

  /// No description provided for @getAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Get FadStore on Android'**
  String get getAppTitle;

  /// No description provided for @getAppBody.
  ///
  /// In en, this message translates to:
  /// **'Install the FadStore app for one-tap installs and update checks.'**
  String get getAppBody;

  /// No description provided for @getAppShort.
  ///
  /// In en, this message translates to:
  /// **'Get app'**
  String get getAppShort;

  /// No description provided for @getAppCardTitle.
  ///
  /// In en, this message translates to:
  /// **'FadStore for Android'**
  String get getAppCardTitle;

  /// No description provided for @downloadApp.
  ///
  /// In en, this message translates to:
  /// **'Download app'**
  String get downloadApp;

  /// No description provided for @copyDownloadLink.
  ///
  /// In en, this message translates to:
  /// **'Copy download link'**
  String get copyDownloadLink;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan with your phone camera'**
  String get scanQr;

  /// No description provided for @androidApp.
  ///
  /// In en, this message translates to:
  /// **'Android app'**
  String get androidApp;

  /// No description provided for @storeIntro.
  ///
  /// In en, this message translates to:
  /// **'Apps from FadSec Lab, built for privacy.'**
  String get storeIntro;

  /// No description provided for @forPlatform.
  ///
  /// In en, this message translates to:
  /// **'for {platform}'**
  String forPlatform(String platform);

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get browse;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start browsing'**
  String get onboardingStart;

  /// No description provided for @onboardingStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStep(int current, int total);

  /// No description provided for @onboardingTitleOne.
  ///
  /// In en, this message translates to:
  /// **'Every FadSec Lab app\nyou love.'**
  String get onboardingTitleOne;

  /// No description provided for @onboardingBodyOne.
  ///
  /// In en, this message translates to:
  /// **'Browse, install, and update them in one place.'**
  String get onboardingBodyOne;

  /// No description provided for @onboardingBodyOneWeb.
  ///
  /// In en, this message translates to:
  /// **'Browse and download the apps you love.'**
  String get onboardingBodyOneWeb;

  /// No description provided for @onboardingTitleTwo.
  ///
  /// In en, this message translates to:
  /// **'Privacy by design.'**
  String get onboardingTitleTwo;

  /// No description provided for @onboardingBodyTwo.
  ///
  /// In en, this message translates to:
  /// **'No tracking. No ads. Open source.'**
  String get onboardingBodyTwo;

  /// No description provided for @onboardingTitleThree.
  ///
  /// In en, this message translates to:
  /// **'Finish setup.'**
  String get onboardingTitleThree;

  /// No description provided for @onboardingBodyThree.
  ///
  /// In en, this message translates to:
  /// **'Allow app installs and download notifications.'**
  String get onboardingBodyThree;

  /// No description provided for @onboardingBodyInstallOnly.
  ///
  /// In en, this message translates to:
  /// **'Allow app installs to finish.'**
  String get onboardingBodyInstallOnly;

  /// No description provided for @onboardingBodyNotificationsOnly.
  ///
  /// In en, this message translates to:
  /// **'Allow download notifications to finish.'**
  String get onboardingBodyNotificationsOnly;

  /// No description provided for @onboardingTitleReady.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set.'**
  String get onboardingTitleReady;

  /// No description provided for @onboardingBodyThreeReady.
  ///
  /// In en, this message translates to:
  /// **'App installs and download notifications are granted.'**
  String get onboardingBodyThreeReady;

  /// No description provided for @onboardingTitleWeb.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set.'**
  String get onboardingTitleWeb;

  /// No description provided for @onboardingBodyWeb.
  ///
  /// In en, this message translates to:
  /// **'Downloads open in your browser. No setup needed.'**
  String get onboardingBodyWeb;

  /// No description provided for @onboardingNoTrackers.
  ///
  /// In en, this message translates to:
  /// **'No trackers'**
  String get onboardingNoTrackers;

  /// No description provided for @onboardingNoDataSharing.
  ///
  /// In en, this message translates to:
  /// **'No data sharing'**
  String get onboardingNoDataSharing;

  /// No description provided for @onboardingNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get onboardingNoAds;

  /// No description provided for @onboardingAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get onboardingAgree;

  /// No description provided for @onboardingAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get onboardingAnd;

  /// No description provided for @onboardingPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get onboardingPrivacyPolicy;

  /// No description provided for @onboardingTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get onboardingTermsOfService;

  /// No description provided for @onboardingNotifications.
  ///
  /// In en, this message translates to:
  /// **'Download notifications'**
  String get onboardingNotifications;

  /// No description provided for @onboardingNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Shows progress while an app downloads.'**
  String get onboardingNotificationsBody;

  /// No description provided for @onboardingInstalls.
  ///
  /// In en, this message translates to:
  /// **'Install apps'**
  String get onboardingInstalls;

  /// No description provided for @onboardingInstallsBody.
  ///
  /// In en, this message translates to:
  /// **'Allow FadStore to install apps.'**
  String get onboardingInstallsBody;

  /// No description provided for @onboardingGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get onboardingGranted;

  /// No description provided for @onboardingAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get onboardingAllow;

  /// No description provided for @onboardingOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get onboardingOpenSettings;

  /// No description provided for @showOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Replay intro'**
  String get showOnboarding;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
