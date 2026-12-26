// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Losfer Key';

  @override
  String get vaultTitle => 'Vault';

  @override
  String get unlockVault => 'Unlock vault';

  @override
  String get enterMasterPassword =>
      'Your master password stays on this device and decrypts your codes';

  @override
  String get createVault => 'Create vault';

  @override
  String get createVaultSubtitle => 'Your master password is never uploaded';

  @override
  String get masterPassword => 'Master password';

  @override
  String get masterPasswordRequired => 'Enter your master password to sync';

  @override
  String get confirmMasterPassword => 'Confirm password';

  @override
  String get unlock => 'Unlock';

  @override
  String get create => 'Create';

  @override
  String get biometricUnlock => 'Biometric unlock';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get passwordTooShort => 'Use at least 8 characters';

  @override
  String get wrongPassword => 'Incorrect master password';

  @override
  String get addAccount => 'Add account';

  @override
  String get scanQr => 'Scan QR';

  @override
  String get manualEntry => 'Enter manually';

  @override
  String get addAccountTitle => 'Add authenticator';

  @override
  String get scanHint => 'Align the QR code with the frame';

  @override
  String get issuer => 'Service';

  @override
  String get accountName => 'Account';

  @override
  String get secret => 'Secret key';

  @override
  String get algorithm => 'Algorithm';

  @override
  String get digits => 'Digits';

  @override
  String get period => 'Period';

  @override
  String get save => 'Save';

  @override
  String get invalidSecret => 'Invalid secret key';

  @override
  String get emptyTitle => 'No codes yet';

  @override
  String get emptyBody => 'Scan a setup QR code or enter a secret key manually';

  @override
  String get copied => 'Copied';

  @override
  String get copyCode => 'Tap to copy code';

  @override
  String get searchHint => 'Search accounts';

  @override
  String get settings => 'Settings';

  @override
  String get lock => 'Lock';

  @override
  String get showQr => 'Show QR';

  @override
  String get shareQrTitle => 'Account QR';

  @override
  String get shareQrHint => 'Keep it private';

  @override
  String get copyUri => 'Copy otpauth URI';

  @override
  String get accountDetails => 'Account details';

  @override
  String get delete => 'Delete account';

  @override
  String get deleteConfirmTitle => 'Delete this account?';

  @override
  String get deleteConfirmBody =>
      'This cannot be undone and will be removed on next sync';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Delete';

  @override
  String get syncTitle => 'GitHub private sync';

  @override
  String get syncDescription =>
      'Ciphertext lives in your own private repo; only you can decrypt it';

  @override
  String get githubToken => 'Personal Access Token';

  @override
  String get repoName => 'Private repository';

  @override
  String get connect => 'Connect';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncSuccess => 'Sync complete';

  @override
  String get syncError => 'Sync failed';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get lastSynced => 'Last synced';

  @override
  String get autoSync => 'Auto sync';

  @override
  String get tokenHint => 'Repo scope only; stored in secure device storage';

  @override
  String get privateRepoOnly => 'Use a private repository';

  @override
  String get never => 'Never';

  @override
  String get updateAvailable => 'Update available';

  @override
  String get updateRequired => 'Update required';

  @override
  String get forceUpdateBody =>
      'This version is no longer supported. Update to continue.';

  @override
  String get updateNow => 'Update now';

  @override
  String get later => 'Later';

  @override
  String get releaseNotes => 'What\'s new';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading';
}
