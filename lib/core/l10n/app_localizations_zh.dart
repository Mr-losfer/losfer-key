// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Losfer Key';

  @override
  String get vaultTitle => '保险库';

  @override
  String get unlockVault => '解锁保险库';

  @override
  String get enterMasterPassword => '主密码仅保存在你的设备上，用于解密口令';

  @override
  String get createVault => '创建保险库';

  @override
  String get createVaultSubtitle => '主密码不会被上传，请妥善保存';

  @override
  String get masterPassword => '主密码';

  @override
  String get masterPasswordRequired => '请输入主密码以同步';

  @override
  String get confirmMasterPassword => '确认主密码';

  @override
  String get unlock => '解锁';

  @override
  String get create => '创建';

  @override
  String get biometricUnlock => '生物识别解锁';

  @override
  String get passwordMismatch => '两次输入的密码不一致';

  @override
  String get passwordTooShort => '主密码至少需要 8 位';

  @override
  String get wrongPassword => '主密码不正确';

  @override
  String get addAccount => '添加账号';

  @override
  String get scanQr => '扫码添加';

  @override
  String get manualEntry => '手动输入';

  @override
  String get addAccountTitle => '添加动态口令';

  @override
  String get scanHint => '将二维码对准取景框';

  @override
  String get issuer => '服务名称';

  @override
  String get accountName => '账号';

  @override
  String get secret => '密钥';

  @override
  String get algorithm => '算法';

  @override
  String get digits => '位数';

  @override
  String get period => '周期';

  @override
  String get save => '保存';

  @override
  String get invalidSecret => '密钥格式无效';

  @override
  String get emptyTitle => '还没有口令';

  @override
  String get emptyBody => '扫描服务商提供的二维码，或手动输入密钥';

  @override
  String get copied => '已复制';

  @override
  String get copyCode => '轻触复制验证码';

  @override
  String get searchHint => '搜索账号';

  @override
  String get settings => '设置';

  @override
  String get lock => '锁定';

  @override
  String get showQr => '出示二维码';

  @override
  String get shareQrTitle => '账号二维码';

  @override
  String get shareQrHint => '仅本人可见，请勿随意展示';

  @override
  String get copyUri => '复制口令 URI';

  @override
  String get accountDetails => '账号详情';

  @override
  String get delete => '删除账号';

  @override
  String get deleteConfirmTitle => '删除这个账号？';

  @override
  String get deleteConfirmBody => '删除后无法恢复，同步时会一并移除';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '删除';

  @override
  String get syncTitle => 'GitHub 私有同步';

  @override
  String get syncDescription => '密文存入你自己的私有仓库，只有你能解密';

  @override
  String get githubToken => 'Personal Access Token';

  @override
  String get repoName => '私有仓库名';

  @override
  String get connect => '连接';

  @override
  String get syncNow => '立即同步';

  @override
  String get syncSuccess => '同步完成';

  @override
  String get syncError => '同步失败';

  @override
  String get disconnect => '断开连接';

  @override
  String get lastSynced => '上次同步';

  @override
  String get autoSync => '自动同步';

  @override
  String get tokenHint => '只需 repo 权限，令牌仅存于设备安全区';

  @override
  String get privateRepoOnly => '请使用私有仓库';

  @override
  String get never => '从未';

  @override
  String get updateAvailable => '发现新版本';

  @override
  String get updateRequired => '需要更新';

  @override
  String get forceUpdateBody => '当前版本已停止服务，请更新后继续使用';

  @override
  String get updateNow => '前往更新';

  @override
  String get later => '稍后';

  @override
  String get releaseNotes => '更新内容';

  @override
  String get close => '关闭';

  @override
  String get done => '完成';

  @override
  String get retry => '重试';

  @override
  String get loading => '载入中';
}
