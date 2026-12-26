import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'Losfer Key'**
  String get appTitle;

  /// No description provided for @vaultTitle.
  ///
  /// In zh, this message translates to:
  /// **'保险库'**
  String get vaultTitle;

  /// No description provided for @unlockVault.
  ///
  /// In zh, this message translates to:
  /// **'解锁保险库'**
  String get unlockVault;

  /// No description provided for @enterMasterPassword.
  ///
  /// In zh, this message translates to:
  /// **'主密码仅保存在你的设备上，用于解密口令'**
  String get enterMasterPassword;

  /// No description provided for @createVault.
  ///
  /// In zh, this message translates to:
  /// **'创建保险库'**
  String get createVault;

  /// No description provided for @createVaultSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'主密码不会被上传，请妥善保存'**
  String get createVaultSubtitle;

  /// No description provided for @masterPassword.
  ///
  /// In zh, this message translates to:
  /// **'主密码'**
  String get masterPassword;

  /// No description provided for @masterPasswordRequired.
  ///
  /// In zh, this message translates to:
  /// **'请输入主密码以同步'**
  String get masterPasswordRequired;

  /// No description provided for @confirmMasterPassword.
  ///
  /// In zh, this message translates to:
  /// **'确认主密码'**
  String get confirmMasterPassword;

  /// No description provided for @unlock.
  ///
  /// In zh, this message translates to:
  /// **'解锁'**
  String get unlock;

  /// No description provided for @create.
  ///
  /// In zh, this message translates to:
  /// **'创建'**
  String get create;

  /// No description provided for @biometricUnlock.
  ///
  /// In zh, this message translates to:
  /// **'生物识别解锁'**
  String get biometricUnlock;

  /// No description provided for @passwordMismatch.
  ///
  /// In zh, this message translates to:
  /// **'两次输入的密码不一致'**
  String get passwordMismatch;

  /// No description provided for @passwordTooShort.
  ///
  /// In zh, this message translates to:
  /// **'主密码至少需要 8 位'**
  String get passwordTooShort;

  /// No description provided for @wrongPassword.
  ///
  /// In zh, this message translates to:
  /// **'主密码不正确'**
  String get wrongPassword;

  /// No description provided for @addAccount.
  ///
  /// In zh, this message translates to:
  /// **'添加账号'**
  String get addAccount;

  /// No description provided for @scanQr.
  ///
  /// In zh, this message translates to:
  /// **'扫码添加'**
  String get scanQr;

  /// No description provided for @manualEntry.
  ///
  /// In zh, this message translates to:
  /// **'手动输入'**
  String get manualEntry;

  /// No description provided for @addAccountTitle.
  ///
  /// In zh, this message translates to:
  /// **'添加动态口令'**
  String get addAccountTitle;

  /// No description provided for @scanHint.
  ///
  /// In zh, this message translates to:
  /// **'将二维码对准取景框'**
  String get scanHint;

  /// No description provided for @issuer.
  ///
  /// In zh, this message translates to:
  /// **'服务名称'**
  String get issuer;

  /// No description provided for @accountName.
  ///
  /// In zh, this message translates to:
  /// **'账号'**
  String get accountName;

  /// No description provided for @secret.
  ///
  /// In zh, this message translates to:
  /// **'密钥'**
  String get secret;

  /// No description provided for @algorithm.
  ///
  /// In zh, this message translates to:
  /// **'算法'**
  String get algorithm;

  /// No description provided for @digits.
  ///
  /// In zh, this message translates to:
  /// **'位数'**
  String get digits;

  /// No description provided for @period.
  ///
  /// In zh, this message translates to:
  /// **'周期'**
  String get period;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @invalidSecret.
  ///
  /// In zh, this message translates to:
  /// **'密钥格式无效'**
  String get invalidSecret;

  /// No description provided for @emptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有口令'**
  String get emptyTitle;

  /// No description provided for @emptyBody.
  ///
  /// In zh, this message translates to:
  /// **'扫描服务商提供的二维码，或手动输入密钥'**
  String get emptyBody;

  /// No description provided for @copied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get copied;

  /// No description provided for @copyCode.
  ///
  /// In zh, this message translates to:
  /// **'轻触复制验证码'**
  String get copyCode;

  /// No description provided for @searchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索账号'**
  String get searchHint;

  /// No description provided for @settings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settings;

  /// No description provided for @lock.
  ///
  /// In zh, this message translates to:
  /// **'锁定'**
  String get lock;

  /// No description provided for @showQr.
  ///
  /// In zh, this message translates to:
  /// **'出示二维码'**
  String get showQr;

  /// No description provided for @shareQrTitle.
  ///
  /// In zh, this message translates to:
  /// **'账号二维码'**
  String get shareQrTitle;

  /// No description provided for @shareQrHint.
  ///
  /// In zh, this message translates to:
  /// **'仅本人可见，请勿随意展示'**
  String get shareQrHint;

  /// No description provided for @copyUri.
  ///
  /// In zh, this message translates to:
  /// **'复制口令 URI'**
  String get copyUri;

  /// No description provided for @accountDetails.
  ///
  /// In zh, this message translates to:
  /// **'账号详情'**
  String get accountDetails;

  /// No description provided for @delete.
  ///
  /// In zh, this message translates to:
  /// **'删除账号'**
  String get delete;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这个账号？'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'删除后无法恢复，同步时会一并移除'**
  String get deleteConfirmBody;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get confirm;

  /// No description provided for @syncTitle.
  ///
  /// In zh, this message translates to:
  /// **'GitHub 私有同步'**
  String get syncTitle;

  /// No description provided for @syncDescription.
  ///
  /// In zh, this message translates to:
  /// **'密文存入你自己的私有仓库，只有你能解密'**
  String get syncDescription;

  /// No description provided for @githubToken.
  ///
  /// In zh, this message translates to:
  /// **'Personal Access Token'**
  String get githubToken;

  /// No description provided for @repoName.
  ///
  /// In zh, this message translates to:
  /// **'私有仓库名'**
  String get repoName;

  /// No description provided for @connect.
  ///
  /// In zh, this message translates to:
  /// **'连接'**
  String get connect;

  /// No description provided for @syncNow.
  ///
  /// In zh, this message translates to:
  /// **'立即同步'**
  String get syncNow;

  /// No description provided for @syncSuccess.
  ///
  /// In zh, this message translates to:
  /// **'同步完成'**
  String get syncSuccess;

  /// No description provided for @syncError.
  ///
  /// In zh, this message translates to:
  /// **'同步失败'**
  String get syncError;

  /// No description provided for @disconnect.
  ///
  /// In zh, this message translates to:
  /// **'断开连接'**
  String get disconnect;

  /// No description provided for @lastSynced.
  ///
  /// In zh, this message translates to:
  /// **'上次同步'**
  String get lastSynced;

  /// No description provided for @autoSync.
  ///
  /// In zh, this message translates to:
  /// **'自动同步'**
  String get autoSync;

  /// No description provided for @tokenHint.
  ///
  /// In zh, this message translates to:
  /// **'只需 repo 权限，令牌仅存于设备安全区'**
  String get tokenHint;

  /// No description provided for @privateRepoOnly.
  ///
  /// In zh, this message translates to:
  /// **'请使用私有仓库'**
  String get privateRepoOnly;

  /// No description provided for @never.
  ///
  /// In zh, this message translates to:
  /// **'从未'**
  String get never;

  /// No description provided for @updateAvailable.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本'**
  String get updateAvailable;

  /// No description provided for @updateRequired.
  ///
  /// In zh, this message translates to:
  /// **'需要更新'**
  String get updateRequired;

  /// No description provided for @forceUpdateBody.
  ///
  /// In zh, this message translates to:
  /// **'当前版本已停止服务，请更新后继续使用'**
  String get forceUpdateBody;

  /// No description provided for @updateNow.
  ///
  /// In zh, this message translates to:
  /// **'前往更新'**
  String get updateNow;

  /// No description provided for @later.
  ///
  /// In zh, this message translates to:
  /// **'稍后'**
  String get later;

  /// No description provided for @releaseNotes.
  ///
  /// In zh, this message translates to:
  /// **'更新内容'**
  String get releaseNotes;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @done.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get done;

  /// No description provided for @retry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In zh, this message translates to:
  /// **'载入中'**
  String get loading;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
