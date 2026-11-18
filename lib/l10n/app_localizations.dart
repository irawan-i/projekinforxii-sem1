import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @topics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topics;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languages;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @editTags.
  ///
  /// In en, this message translates to:
  /// **'Edit tags'**
  String get editTags;

  /// No description provided for @saveTags.
  ///
  /// In en, this message translates to:
  /// **'Save tags'**
  String get saveTags;

  /// No description provided for @tagRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one topic and one language, up to six tags.'**
  String get tagRequired;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No discussions match these filters.'**
  String get noMatches;

  /// No description provided for @text0.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get text0;

  /// No description provided for @text1.
  ///
  /// In en, this message translates to:
  /// **'Moderation'**
  String get text1;

  /// No description provided for @text2.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get text2;

  /// No description provided for @text3.
  ///
  /// In en, this message translates to:
  /// **'Preview · Sample members and discussions · Changes are temporary'**
  String get text3;

  /// No description provided for @text4.
  ///
  /// In en, this message translates to:
  /// **'Ideas worth discussing.'**
  String get text4;

  /// No description provided for @text5.
  ///
  /// In en, this message translates to:
  /// **'Your debate club, beyond the meeting.'**
  String get text5;

  /// No description provided for @text6.
  ///
  /// In en, this message translates to:
  /// **'Start a discussion'**
  String get text6;

  /// No description provided for @text7.
  ///
  /// In en, this message translates to:
  /// **'Search discussions'**
  String get text7;

  /// No description provided for @text8.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get text8;

  /// No description provided for @text9.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get text9;

  /// No description provided for @text10.
  ///
  /// In en, this message translates to:
  /// **'Refresh discussions'**
  String get text10;

  /// No description provided for @text11.
  ///
  /// In en, this message translates to:
  /// **'My discussions'**
  String get text11;

  /// No description provided for @text12.
  ///
  /// In en, this message translates to:
  /// **'The conversation starts with you.'**
  String get text12;

  /// No description provided for @text13.
  ///
  /// In en, this message translates to:
  /// **'No discussions found.'**
  String get text13;

  /// No description provided for @text14.
  ///
  /// In en, this message translates to:
  /// **'Share the first motion with your club.'**
  String get text14;

  /// No description provided for @text15.
  ///
  /// In en, this message translates to:
  /// **'Try another search or topic.'**
  String get text15;

  /// No description provided for @text16.
  ///
  /// In en, this message translates to:
  /// **'Listen generously. Disagree thoughtfully. Back your ideas with evidence.'**
  String get text16;

  /// No description provided for @text17.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get text17;

  /// No description provided for @text18.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get text18;

  /// No description provided for @text19.
  ///
  /// In en, this message translates to:
  /// **'Discussion'**
  String get text19;

  /// No description provided for @text20.
  ///
  /// In en, this message translates to:
  /// **'Discussion actions'**
  String get text20;

  /// No description provided for @text21.
  ///
  /// In en, this message translates to:
  /// **'Report discussion'**
  String get text21;

  /// No description provided for @text22.
  ///
  /// In en, this message translates to:
  /// **'Unpin discussion'**
  String get text22;

  /// No description provided for @text23.
  ///
  /// In en, this message translates to:
  /// **'Pin discussion'**
  String get text23;

  /// No description provided for @text24.
  ///
  /// In en, this message translates to:
  /// **'Reopen discussion'**
  String get text24;

  /// No description provided for @text25.
  ///
  /// In en, this message translates to:
  /// **'Close discussion'**
  String get text25;

  /// No description provided for @text26.
  ///
  /// In en, this message translates to:
  /// **'Remove discussion'**
  String get text26;

  /// No description provided for @text27.
  ///
  /// In en, this message translates to:
  /// **'Remove discussion?'**
  String get text27;

  /// No description provided for @text28.
  ///
  /// In en, this message translates to:
  /// **'This removes the discussion and all its replies.'**
  String get text28;

  /// No description provided for @text29.
  ///
  /// In en, this message translates to:
  /// **'A fresh perspective starts here.'**
  String get text29;

  /// No description provided for @text30.
  ///
  /// In en, this message translates to:
  /// **'Be the first to respond to this motion.'**
  String get text30;

  /// No description provided for @text31.
  ///
  /// In en, this message translates to:
  /// **'Reply actions'**
  String get text31;

  /// No description provided for @text32.
  ///
  /// In en, this message translates to:
  /// **'Remove reply?'**
  String get text32;

  /// No description provided for @text33.
  ///
  /// In en, this message translates to:
  /// **'This reply will be permanently removed.'**
  String get text33;

  /// No description provided for @text34.
  ///
  /// In en, this message translates to:
  /// **'Report reply'**
  String get text34;

  /// No description provided for @text35.
  ///
  /// In en, this message translates to:
  /// **'Remove reply'**
  String get text35;

  /// No description provided for @text36.
  ///
  /// In en, this message translates to:
  /// **'This discussion is closed. You can still read the arguments.'**
  String get text36;

  /// No description provided for @text37.
  ///
  /// In en, this message translates to:
  /// **'Add your perspective'**
  String get text37;

  /// No description provided for @text38.
  ///
  /// In en, this message translates to:
  /// **'You can agree, disagree, or explore the question.'**
  String get text38;

  /// No description provided for @text39.
  ///
  /// In en, this message translates to:
  /// **'Your argument'**
  String get text39;

  /// No description provided for @text40.
  ///
  /// In en, this message translates to:
  /// **'Make your case. What evidence supports your view?'**
  String get text40;

  /// No description provided for @text41.
  ///
  /// In en, this message translates to:
  /// **'Post reply'**
  String get text41;

  /// No description provided for @text42.
  ///
  /// In en, this message translates to:
  /// **'Your reply has been added.'**
  String get text42;

  /// No description provided for @text43.
  ///
  /// In en, this message translates to:
  /// **'Exploring'**
  String get text43;

  /// No description provided for @text44.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get text44;

  /// No description provided for @text45.
  ///
  /// In en, this message translates to:
  /// **'Against'**
  String get text45;

  /// No description provided for @text46.
  ///
  /// In en, this message translates to:
  /// **'What’s on your mind?'**
  String get text46;

  /// No description provided for @text47.
  ///
  /// In en, this message translates to:
  /// **'Frame a clear motion. Give everyone a place to begin.'**
  String get text47;

  /// No description provided for @text48.
  ///
  /// In en, this message translates to:
  /// **'Discussion title'**
  String get text48;

  /// No description provided for @text49.
  ///
  /// In en, this message translates to:
  /// **'Should schools start later in the morning?'**
  String get text49;

  /// No description provided for @text50.
  ///
  /// In en, this message translates to:
  /// **'Opening argument'**
  String get text50;

  /// No description provided for @text51.
  ///
  /// In en, this message translates to:
  /// **'Introduce the question, share your reasoning, and link to evidence if you have it.'**
  String get text51;

  /// No description provided for @text52.
  ///
  /// In en, this message translates to:
  /// **'Publish discussion'**
  String get text52;

  /// No description provided for @text53.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get text53;

  /// No description provided for @text54.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get text54;

  /// No description provided for @text55.
  ///
  /// In en, this message translates to:
  /// **'Club administrator'**
  String get text55;

  /// No description provided for @text56.
  ///
  /// In en, this message translates to:
  /// **'Debate club member'**
  String get text56;

  /// No description provided for @text57.
  ///
  /// In en, this message translates to:
  /// **'A new voice in the conversation.'**
  String get text57;

  /// No description provided for @text58.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get text58;

  /// No description provided for @text59.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get text59;

  /// No description provided for @text60.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get text60;

  /// No description provided for @text61.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get text61;

  /// No description provided for @text62.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get text62;

  /// No description provided for @text63.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get text63;

  /// No description provided for @text64.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get text64;

  /// No description provided for @text65.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get text65;

  /// No description provided for @text66.
  ///
  /// In en, this message translates to:
  /// **'You can log back in with your email and password.'**
  String get text66;

  /// No description provided for @text67.
  ///
  /// In en, this message translates to:
  /// **'Member profile'**
  String get text67;

  /// No description provided for @text68.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get text68;

  /// No description provided for @text69.
  ///
  /// In en, this message translates to:
  /// **'Your interests, your favorite topics, your perspective.'**
  String get text69;

  /// No description provided for @text70.
  ///
  /// In en, this message translates to:
  /// **'Save profile'**
  String get text70;

  /// No description provided for @text71.
  ///
  /// In en, this message translates to:
  /// **'Report content'**
  String get text71;

  /// No description provided for @text72.
  ///
  /// In en, this message translates to:
  /// **'Help keep the conversation constructive. Tell the administrator what needs attention.'**
  String get text72;

  /// No description provided for @text73.
  ///
  /// In en, this message translates to:
  /// **'Reason for reporting'**
  String get text73;

  /// No description provided for @text74.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get text74;

  /// No description provided for @text75.
  ///
  /// In en, this message translates to:
  /// **'Report sent to the club administrator.'**
  String get text75;

  /// No description provided for @text76.
  ///
  /// In en, this message translates to:
  /// **'Keep the floor open.'**
  String get text76;

  /// No description provided for @text77.
  ///
  /// In en, this message translates to:
  /// **'Review concerns, manage members, and keep debate constructive.'**
  String get text77;

  /// No description provided for @text78.
  ///
  /// In en, this message translates to:
  /// **'Refresh moderation'**
  String get text78;

  /// No description provided for @text79.
  ///
  /// In en, this message translates to:
  /// **'Reports to review'**
  String get text79;

  /// No description provided for @text80.
  ///
  /// In en, this message translates to:
  /// **'New content reports will appear here.'**
  String get text80;

  /// No description provided for @text81.
  ///
  /// In en, this message translates to:
  /// **'You’re all caught up.'**
  String get text81;

  /// No description provided for @text82.
  ///
  /// In en, this message translates to:
  /// **'View discussion'**
  String get text82;

  /// No description provided for @text83.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get text83;

  /// No description provided for @text84.
  ///
  /// In en, this message translates to:
  /// **'Club members'**
  String get text84;

  /// No description provided for @text85.
  ///
  /// In en, this message translates to:
  /// **'Suspending a member prevents login and ends their active sessions.'**
  String get text85;

  /// No description provided for @text86.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get text86;

  /// No description provided for @text87.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get text87;

  /// No description provided for @text88.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get text88;

  /// No description provided for @text89.
  ///
  /// In en, this message translates to:
  /// **'Restore access'**
  String get text89;

  /// No description provided for @text90.
  ///
  /// In en, this message translates to:
  /// **'Suspend member'**
  String get text90;

  /// No description provided for @text91.
  ///
  /// In en, this message translates to:
  /// **'Restore member?'**
  String get text91;

  /// No description provided for @text92.
  ///
  /// In en, this message translates to:
  /// **'Suspend member?'**
  String get text92;

  /// No description provided for @text93.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get text93;

  /// No description provided for @text94.
  ///
  /// In en, this message translates to:
  /// **'Log in to catch up and contribute.'**
  String get text94;

  /// No description provided for @text95.
  ///
  /// In en, this message translates to:
  /// **'Make yourself heard.'**
  String get text95;

  /// No description provided for @text96.
  ///
  /// In en, this message translates to:
  /// **'Create your profile to join the conversation.'**
  String get text96;

  /// No description provided for @text97.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get text97;

  /// No description provided for @text98.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get text98;

  /// No description provided for @text99.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get text99;

  /// No description provided for @text100.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get text100;

  /// No description provided for @text101.
  ///
  /// In en, this message translates to:
  /// **'Use 8 or more characters (maximum 72 bytes).'**
  String get text101;

  /// No description provided for @text102.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get text102;

  /// No description provided for @text103.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get text103;

  /// No description provided for @text104.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get text104;

  /// No description provided for @text105.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get text105;

  /// No description provided for @text106.
  ///
  /// In en, this message translates to:
  /// **'Already a member? Log in'**
  String get text106;

  /// No description provided for @text107.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get text107;

  /// No description provided for @text108.
  ///
  /// In en, this message translates to:
  /// **'A good debate starts with respect. Challenge ideas, not people.'**
  String get text108;

  /// No description provided for @text109.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get text109;

  /// No description provided for @text110.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get text110;

  /// No description provided for @text111.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get text111;

  /// No description provided for @text112.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get text112;

  /// No description provided for @text113.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get text113;

  /// No description provided for @text114.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get text114;

  /// No description provided for @text115.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get text115;

  /// No description provided for @text116.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the club server. Check your connection and make sure the PHP server is running.'**
  String get text116;

  /// No description provided for @requiredText.
  ///
  /// In en, this message translates to:
  /// **'{label} needs at least {count} characters.'**
  String requiredText(String label, int count);

  /// No description provided for @replyCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reply} other{{count} replies}}'**
  String replyCount(int count);

  /// No description provided for @conversationCount.
  ///
  /// In en, this message translates to:
  /// **'The conversation · {count}'**
  String conversationCount(int count);

  /// No description provided for @reportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by {name}'**
  String reportedBy(String name);

  /// No description provided for @restoreMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will be able to log in again.'**
  String restoreMemberMessage(String name);

  /// No description provided for @suspendMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will lose access until restored.'**
  String suspendMemberMessage(String name);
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
      <String>['en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
