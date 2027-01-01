import { common } from '@kit.AbilityKit';
import { pasteboard } from '@kit.BasicServicesKit';
import { promptAction, router, window } from '@kit.ArkUI';
import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { DeviceForms, Layout } from '../common/Layout';
import { T } from '../common/I18n';
import {
  AccountSession,
  Device,
  HistoryEntry,
  QuickApp,
  SessionParams
} from '../models/Models';
import { Store } from '../services/Store';
import { DeviceIdentity } from '../services/DeviceIdentity';
import { ThemeManager } from '../services/ThemeManager';
import { SystemBars } from '../common/SystemBars';
import { OsmiumApi } from '../services/OsmiumApi';
import { HostService } from '../services/HostService';
import { KnockInvite, KnockShareService } from '../services/KnockShareService';
import { DevicesView } from '../views/DevicesView';
import { QuickLaunchView } from '../views/QuickLaunchView';
import { ConnectView } from '../views/ConnectView';
import { MeView } from '../views/MeView';
import { LoginView } from '../views/LoginView';
import { BottomDock } from '../components/Dock';
import { Onboarding } from '../components/Onboarding';

class ShellNav {
  label: string = '';
  icon: string = '';
  hint: string = '';

  constructor(label: string, icon: string, hint: string) {
    this.label = label;
    this.icon = icon;
    this.hint = hint;
  }
}

@Entry
@Component
struct Index {
  @StorageLink('isDark') isDark: boolean = false;
  @StorageLink('themeMode') themeMode: string = 'system';
  @StorageLink('lang') lang: string = 'zh-Hans';
  @StorageLink('onboarding_done') onboardingDone: boolean = false;
  @StorageLink('deviceForm') deviceForm: string = 'phone';
  @StorageLink('uiMode') uiMode: string = 'auto';
  @StorageLink('knockShareEnabled') @Watch('onKnockShareSetting') knockShareEnabled: boolean = false;
  @StorageLink('pendingShareLink') @Watch('onPendingShareLink') pendingShareLink: string = '';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  private trf(key: string, a: string, b: string = '', c: string = ''): string {
    return T.fl(key, this.lang, a, b, c);
  }

  @State tab: number = 0;
  @State session: AccountSession | null = null;
  @State devices: Device[] = [];
  @State apps: QuickApp[] = [];
  @State history: HistoryEntry[] = [];
  @State loadingDevices: boolean = false;
  @State loadingApps: boolean = false;
  @State deviceError: string = '';
  @State appError: string = '';
  @State showLogin: boolean = false;
  @State showActions: boolean = false;
  @State actionDevice: Device = new Device();
  @State renaming: boolean = false;
  @State requestingRemoteUpdate: boolean = false;
  @State renameText: string = '';
  @State vpWidth: number = 360;
  @State bottomInset: number = 0;
  @State sidebarCollapsed: boolean = false;

  private lastReload: number = 0;

  private navEntries: ShellNav[] = [
    new ShellNav('设备', 'devices', '管理已绑定的远程设备'),
    new ShellNav('快启', 'grid', '一键启动常用应用'),
    new ShellNav('连接', 'bolt', '输入设备码或扫描二维码'),
    new ShellNav('我的', 'user', '账号、外观与安全')
  ];

  aboutToAppear(): void {
    this.bootstrap();
    this.syncSystemBars();
    this.bindWindowSize();
    this.onKnockShareSetting();
    this.handlePendingShareLink();
  }

  private bindWindowSize(): void {
    const context = getContext(this) as common.UIAbilityContext;
    window.getLastWindow(context).then((win: window.Window) => {
      const rect = win.getWindowProperties().windowRect;
      this.vpWidth = px2vp(rect.width);
      Layout.setWindowSize(px2vp(rect.width), px2vp(rect.height));
      this.syncBottomInset(win);
      win.on('windowSizeChange', (size: window.Size) => {
        this.vpWidth = px2vp(size.width);
        Layout.setWindowSize(px2vp(size.width), px2vp(size.height));
        this.syncBottomInset(win);
      });
    }).catch(() => {
    });
  }

  private onKnockShareSetting(): void {
    const context = getContext(this) as common.UIAbilityContext;
    if (this.knockShareEnabled) {
      KnockShareService.shared().start(context);
    } else {
      KnockShareService.shared().stop();
    }
  }

  private onPendingShareLink(): void {
    this.handlePendingShareLink();
  }

  private handlePendingShareLink(): void {
    if (this.pendingShareLink.length === 0 || !this.onboardingDone || this.showLogin || this.session === null) {
      return;
    }
    const invite: KnockInvite | null = KnockShareService.parseInvite(this.pendingShareLink);
    this.pendingShareLink = '';
    if (invite === null) {
      return;
    }
    const name = invite.deviceName.length > 0 ? invite.deviceName : this.tr('远程设备');
    this.openSession(invite.deviceId, name, invite.accessCode, false);
  }

  private syncBottomInset(win: window.Window): void {
    try {
      const sys = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
      const indicator = win.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
      const bottom = Math.max(sys.bottomRect.height, indicator.bottomRect.height);
      this.bottomInset = bottom > 0 ? px2vp(bottom) : 0;
    } catch (e) {
      this.bottomInset = 0;
    }
  }

  /** Height reserved above the floating dock so content stops above it. */
  private dockReserve(): number {
    return 60 + this.bottomInset + 8;
  }

  onPageShow(): void {
    this.history = Store.loadHistory();
    if (Store.getBool('host_allowed', false) && this.session !== null) {
      HostService.shared().start();
    }
    if (Store.getBool('devices_dirty', false)) {
      Store.setBool('devices_dirty', false);
      this.devices = Store.loadDevices();
      if (this.session !== null) {
        this.reload(true);
      }
    }
    const context = getContext(this) as common.UIAbilityContext;
    window.getLastWindow(context).then((win: window.Window) => {
      if (Layout.isPhone() && Layout.deviceForm() === 'phone') {
        win.setPreferredOrientation(window.Orientation.PORTRAIT).catch(() => {
        });
      }
    }).catch(() => {
    });
    if (this.session !== null && Date.now() - this.lastReload > 60000) {
      this.reload();
    }
    this.handlePendingShareLink();
    this.syncSystemBars();
  }

  private syncSystemBars(): void {
    const context = getContext(this) as common.UIAbilityContext;
    SystemBars.apply(context, this.showLogin || this.isDark);
  }

  private bootstrap(): void {
    this.history = Store.loadHistory();
    const saved = Store.loadSession();
    if (saved !== null && !saved.isDemo && (saved.stoken.length === 0 || saved.ltoken.length === 0)) {
      Store.saveSession(null);
      Store.clearDevices();
      this.showSignedOut();
      return;
    }
    this.session = saved;
    if (this.session === null) {
      this.showLogin = true;
      return;
    }
    this.showLogin = false;
    this.devices = Store.loadDevices();
    this.lastReload = Store.getNumber('devices_synced_at', 0);
    if (this.lastReload === 0 || Date.now() - this.lastReload > 30000) {
      this.reload();
    }
  }

  private async reload(force: boolean = false): Promise<void> {
    const current = this.session;
    if (current === null) {
      return;
    }
    this.lastReload = Date.now();
    if (!force && Store.getNumber('devices_cooldown_until', 0) > Date.now()) {
      this.loadingDevices = false;
      this.loadingApps = false;
      if (this.devices.length === 0) {
        this.deviceError = '请求过于频繁，请稍后再试';
        this.appError = '请求过于频繁，请稍后再试';
      }
      return;
    }
    this.loadingDevices = true;
    this.loadingApps = true;
    this.deviceError = '';
    this.appError = '';

    try {
      const deviceOutcome = await OsmiumApi.fetchDevices(current);
      this.loadingDevices = false;
      if (deviceOutcome.ok) {
        this.devices = deviceOutcome.devices;
        this.deviceError = '';
        Store.saveDevices(this.devices);
        Store.setNumber('devices_synced_at', Date.now());
        Store.setNumber('devices_cooldown_until', 0);
      } else {
        this.deviceError = deviceOutcome.message;
        if (deviceOutcome.rateLimited) {
          Store.setNumber('devices_cooldown_until', Date.now() + 300000);
          this.loadingApps = false;
          if (this.devices.length === 0) {
            this.appError = deviceOutcome.message;
          } else {
            this.deviceError = '';
            this.appError = '';
          }
          return;
        }
      }

      const appOutcome = await OsmiumApi.fetchQuickApps(current);
      this.loadingApps = false;
      if (appOutcome.ok) {
        this.apps = appOutcome.apps;
        this.appError = '';
      } else {
        this.appError = appOutcome.message;
      }
    } catch (e) {
      const err = e as Error;
      console.info('NexaOsmium reload failed: ' + (err.message === undefined ? 'unknown' : err.message));
      this.loadingDevices = false;
      this.loadingApps = false;
      this.deviceError = '设备数据解析失败，请稍后重试';
      this.appError = '快捷启动数据解析失败，请稍后重试';
    }
  }

  private toast(message: string): void {
    promptAction.showToast({ message: message, duration: 2200 });
  }

  private openExternal(url: string): void {
    const context = getContext(this) as common.UIAbilityContext;
    context.openLink(url).catch(() => {
      this.toast(this.tr('无法打开链接'));
    });
  }

  private openFeedbackEmail(): void {
    const context = getContext(this) as common.UIAbilityContext;
    context.openLink('mailto:support@nexacloud.cn').catch(() => {
      const data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, 'support@nexacloud.cn');
      pasteboard.getSystemPasteboard().setData(data).then(() => {
        this.toast(this.tr('已复制邮箱 support@nexacloud.cn'));
      }).catch(() => {
        this.toast('support@nexacloud.cn');
      });
    });
  }

  private showFeedback(): void {
    AlertDialog.show({
      title: this.tr('帮助与反馈'),
      message: this.tr('选择反馈方式：发送邮件至 support@nexacloud.cn，或在 GitHub 提交 Issue。'),
      autoCancel: true,
      primaryButton: {
        value: this.tr('发送邮件'),
        action: () => {
          this.openFeedbackEmail();
        }
      },
      secondaryButton: {
        value: 'GitHub Issue',
        action: () => {
          this.openExternal('https://github.com/nexacloud-cn/nexaosmium/issues');
        }
      }
    });
  }

  private openSession(deviceId: string, deviceName: string, accessCode: string, sameAccount: boolean,
    viewOnly: boolean = false, quickApp: QuickApp | null = null): void {
    HostService.shared().stop(true);
    const known = DeviceIdentity.findOnlineDevice(this.devices, deviceId);
    if (known?.allowRemote === false) return;
    const entry = new HistoryEntry();
    entry.deviceId = deviceId;
    entry.deviceName = deviceName;
    entry.accessCode = accessCode;
    entry.sameAccount = sameAccount && (accessCode.trim().length === 0 ||
      DeviceIdentity.findDevice(this.devices, deviceId) !== undefined);
    entry.lastConnectedAt = Math.floor(Date.now() / 1000);
    Store.addHistory(entry);
    this.history = Store.loadHistory();

    const params = new SessionParams();
    params.deviceId = deviceId;
    params.deviceName = deviceName;
    params.accessCode = accessCode;
    params.sameAccount = sameAccount;
    params.viewOnly = viewOnly || known?.allowInput === false;
    params.quickApp = quickApp;
    router.pushUrl({ url: 'pages/SessionPage', params: params });
  }

  private launchApp(selected: QuickApp): void {
    const app = this.apps.find((item: QuickApp) =>
      item.id === selected.id && item.deviceId === selected.deviceId);
    const host = DeviceIdentity.findDevice(this.devices, selected.deviceId);
    if (!app || !host || !QuickApp.canLaunch(app, host, this.session?.userId ?? '')) {
      this.toast(this.tr('无法启动所选应用'));
      return;
    }
    this.openSession(app.deviceId, host.displayName(), '', true, !host.allowInput, app);
  }

  private connectDevice(device: Device): void {
    this.openSession(device.deviceId, device.displayName(), '', true);
  }

  private openActions(device: Device): void {
    this.actionDevice = device;
    this.renaming = false;
    this.renameText = device.displayName();
    this.showActions = true;
  }

  private removeHistory(entry: HistoryEntry): void {
    const next: HistoryEntry[] = [];
    for (let i = 0; i < this.history.length; i++) {
      if (this.history[i].deviceId !== entry.deviceId) {
        next.push(this.history[i]);
      }
    }
    Store.saveHistory(next);
    this.history = next;
  }

  private themeLabel(): string {
    if (this.themeMode === 'light') {
      return this.tr('浅色');
    }
    if (this.themeMode === 'dark') {
      return this.tr('深色');
    }
    return this.tr('跟随系统');
  }

  private cycleTheme(): void {
    let next = 'system';
    if (this.themeMode === 'system') {
      next = 'light';
    } else if (this.themeMode === 'light') {
      next = 'dark';
    } else {
      next = 'system';
    }
    const context = getContext(this) as common.UIAbilityContext;
    ThemeManager.apply(next, context);
  }

  private showSignedOut(): void {
    this.session = null;
    this.loadingDevices = false;
    this.loadingApps = false;
    this.devices = [];
    this.apps = [];
    this.history = [];
    this.showActions = false;
    this.showLogin = true;
  }

  private logout(): void {
    AlertDialog.show({
      title: this.tr('退出登录'),
      message: this.tr('退出后本机将清除账号令牌，设备列表需要重新登录后同步。'),
      autoCancel: true,
      primaryButton: {
        value: this.tr('取消'),
        action: () => {
        }
      },
      secondaryButton: {
        value: this.tr('退出'),
        fontColor: C.red,
        action: () => {
          Store.saveSession(null);
          Store.clearDevices();
          this.session = null;
          this.devices = [];
          this.apps = [];
          this.showLogin = true;
          this.syncSystemBars();
          this.toast(this.tr('已退出登录'));
        }
      }
    });
  }

  private async applyRename(): Promise<void> {
    const name = this.renameText.trim();
    if (name.length === 0) {
      this.toast(this.tr('设备名称不能为空'));
      return;
    }
    const current = this.session;
    if (current !== null) {
      const result = await OsmiumApi.renameDevice(current, this.actionDevice.deviceId, name);
      if (!result.ok) {
        this.toast(result.message);
        return;
      }
    }
    const next: Device[] = [];
    for (let i = 0; i < this.devices.length; i++) {
      const device = this.devices[i];
      if (device.deviceId === this.actionDevice.deviceId) {
        device.customName = name;
        device.tags = device.buildTags();
      }
      next.push(device);
    }
    this.devices = next;
    this.actionDevice.customName = name;
    Store.saveDevices(this.devices);
    if (this.actionDevice.deviceId === DeviceIdentity.getDeviceId()) {
      DeviceIdentity.setDeviceName(name);
      Store.setBool('devices_dirty', true);
    }
    this.renaming = false;
    this.toast(this.tr('设备已重命名'));
  }

  private async powerDevice(): Promise<void> {
    const current = this.session;
    const action = this.actionDevice.isOnline ? 'shutdown' : 'wake';
    if (current !== null) {
      const result = await OsmiumApi.powerDevice(current, this.actionDevice.deviceId, action);
      if (!result.ok) {
        this.toast(result.message);
        return;
      }
    }
    this.toast(action === 'wake' ? this.tr('已发送开机指令') : this.tr('已发送关机指令'));
  }

  private confirmRemoteUpdate(): void {
    const session = this.session;
    const device = this.actionDevice;
    if (this.requestingRemoteUpdate || session === null || session.isDemo ||
      !device.isOnline || !device.supportsRemoteUpdate || device.deviceId === DeviceIdentity.getDeviceId()) return;
    this.showActions = false;
    AlertDialog.show({
      title: this.tr('远程更新'),
      message: this.trf('让{0}检查并安装最新可用版本？更新期间，该设备会暂时离线。', device.displayName()),
      autoCancel: true,
      primaryButton: { value: this.tr('取消'), action: () => {} },
      secondaryButton: {
        value: this.tr('远程更新'),
        action: () => { this.requestRemoteUpdate(session, device.deviceId); }
      }
    });
  }

  private async requestRemoteUpdate(session: AccountSession, deviceId: string): Promise<void> {
    if (this.requestingRemoteUpdate || this.session?.userId !== session.userId) return;
    this.requestingRemoteUpdate = true;
    try {
      const result = await OsmiumApi.requestDeviceUpdate(session, deviceId);
      if (this.session?.userId !== session.userId) return;
      switch (result) {
        case 'started': this.toast(this.tr('目标设备已启动更新。')); break;
        case 'current': this.toast(this.tr('目标设备已是最新可用版本。')); break;
        case 'busy': this.toast(this.tr('目标设备正在使用中，请等设备空闲后重试。')); break;
        case 'unavailable': this.toast(this.tr('目标设备已离线或暂不支持远程更新。')); break;
        case 'unconfirmed': this.toast(this.tr('未收到目标设备的确认，请稍后查看设备状态。')); break;
        default: this.toast(this.tr('未能启动远程更新，请稍后重试。'));
      }
    } finally {
      this.requestingRemoteUpdate = false;
    }
  }

  private removeDevice(): void {
    const device = this.actionDevice;
    AlertDialog.show({
      title: this.tr('移除设备'),
      message: this.trf('确定要从账号中移除「{0}」吗？此操作不会卸载主机端。', device.displayName()),
      autoCancel: true,
      primaryButton: {
        value: this.tr('取消'),
        action: () => {
        }
      },
      secondaryButton: {
        value: this.tr('移除'),
        fontColor: C.red,
        action: () => {
          this.performRemove(device);
        }
      }
    });
  }

  private async performRemove(device: Device): Promise<void> {
    const current = this.session;
    if (current !== null) {
      const result = await OsmiumApi.removeDevice(current, device.deviceId);
      if (!result.ok) {
        this.toast(result.message);
        return;
      }
    }
    const next: Device[] = [];
    for (let i = 0; i < this.devices.length; i++) {
      if (this.devices[i].deviceId !== device.deviceId) {
        next.push(this.devices[i]);
      }
    }
    this.devices = next;
    Store.saveDevices(this.devices);
    this.showActions = false;
    this.toast(this.tr('设备已移除'));
  }

  private onLoginSuccess(session: AccountSession): void {
    this.session = session;
    this.history = Store.loadHistory();
    this.showLogin = false;
    this.syncSystemBars();
    this.toast(this.trf('欢迎回来，{0}', session.displayName()));
    this.reload(true);
    this.handlePendingShareLink();
  }

  private desktopMode(): boolean {
    return Layout.isDesktopForm();
  }

  private formLabel(): string {
    const option = DeviceForms.find(this.deviceForm);
    return this.tr(option.label);
  }

  private goLogin(): void {
    this.showLogin = true;
    this.syncSystemBars();
  }

  private onTabSelected(index: number): void {
    this.tab = index;
  }

  @Builder
  sheetRow(icon: string, title: string, subtitle: string, danger: boolean, first: boolean, action: () => void) {
    Column() {
      if (!first) {
        Divider()
          .strokeWidth(0.5)
          .color(C.line(this.isDark))
          .margin({ left: 45, right: 14 })
      }

      Row({ space: 12 }) {
        AppIcon({
          name: icon,
          iconSize: 19,
          color: danger ? C.red : C.text2(this.isDark),
          strokeWidth: 1.8
        })

        Column({ space: 2 }) {
          Text(this.tr(title))
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(danger ? C.red : C.text(this.isDark))
          if (subtitle.length > 0) {
            Text(this.tr(subtitle))
              .fontSize(11.5)
              .fontColor(C.text3(this.isDark))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        AppIcon({ name: 'chevronRight', iconSize: 14, color: C.text4(this.isDark), strokeWidth: 2 })
      }
      .width('100%')
      .height(58)
      .padding({ left: 15, right: 13 })
      .onClick(action)
    }
    .width('100%')
  }

  @Builder
  deviceSheet() {
    Column() {
      // Device summary: identity, presence and short code in one quiet block.
      Row({ space: 13 }) {
        Stack() {
          AppIcon({
            name: this.actionDevice.isComputer() ? 'monitor' : 'phone',
            iconSize: 23,
            color: C.text2(this.isDark),
            strokeWidth: 1.6
          })
        }
        .width(48)
        .height(48)
        .borderRadius(10)
        .backgroundColor(C.fill(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })

        Column({ space: 4 }) {
          Text(this.actionDevice.displayName())
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.text(this.isDark))
            .letterSpacing(-0.1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Row({ space: 6 }) {
            Row({ space: 4 }) {
              Circle()
                .width(5)
                .height(5)
                .fill(this.actionDevice.isOnline ? C.green : C.text4(this.isDark))
              Text(this.actionDevice.isOnline ? this.tr('在线') : this.tr('离线'))
                .fontSize(TextStyles.tiny)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.actionDevice.isOnline ? C.text2(this.isDark) : C.text3(this.isDark))
            }
            Text('·')
              .fontSize(TextStyles.tiny)
              .fontColor(C.text4(this.isDark))
            Text(DeviceIdentity.format(this.actionDevice.deviceId))
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 2, right: 2, top: 4, bottom: 14 })

      if (this.renaming) {
        Column({ space: 12 }) {
          Text(this.tr('重命名设备'))
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.text(this.isDark))
            .width('100%')

          TextInput({ placeholder: this.tr('新的设备名称'), text: this.renameText })
            .placeholderColor(C.text3(this.isDark))
            .fontColor(C.text(this.isDark))
            .fontSize(TextStyles.body2)
            .height(48)
            .padding({ left: 14, right: 14 })
            .selectAll(true)
            .defaultFocus(true)
            .borderRadius(12)
            .backgroundColor(C.fill(this.isDark))
            .onChange((value: string) => {
              this.renameText = value;
            })
            .onSubmit(() => {
              this.applyRename();
            })

          Row({ space: 10 }) {
            Text(this.tr('取消'))
              .fontSize(TextStyles.body2)
              .fontWeight(FontWeight.Medium)
              .fontColor(C.text2(this.isDark))
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(42)
              .borderRadius(8)
              .backgroundColor(C.fill(this.isDark))
              .onClick(() => {
                this.renaming = false;
              })

            Text(this.tr('保存'))
              .fontSize(TextStyles.body2)
              .fontWeight(FontWeight.Medium)
              .fontColor(C.inkFg(this.isDark))
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
              .height(42)
              .borderRadius(8)
              .backgroundColor(C.ink(this.isDark))
              .onClick(() => {
                this.applyRename();
              })
          }
          .width('100%')
        }
        .width('100%')
        .padding({ top: 2, bottom: 4 })
        .alignItems(HorizontalAlign.Start)
      } else {
        // Primary action: entering the remote session (ink / paper inversion).
        Row({ space: 12 }) {
          Text(this.tr('连接到设备'))
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.inkFg(this.isDark))
            .layoutWeight(1)

          AppIcon({ name: 'arrowRight', iconSize: 17, color: C.inkFg(this.isDark), strokeWidth: 2 })
        }
        .width('100%')
        .height(52)
        .padding({ left: 16, right: 16 })
        .borderRadius(C.radiusSmall)
        .backgroundColor(C.ink(this.isDark))
        .hoverEffect(HoverEffect.Highlight)
        .onClick(() => {
          this.showActions = false;
          this.connectDevice(this.actionDevice);
        })

        // Secondary actions grouped on a single quiet surface.
        Column() {
          this.sheetRow('edit', '重命名设备', '', false, true, () => {
            this.renaming = true;
          })
          if (this.actionDevice.allowRemotePower) {
            this.sheetRow('power', this.actionDevice.isOnline ? '远程关机' : '远程开机',
              '', false, false, () => {
                this.powerDevice();
              })
          }
          if (this.actionDevice.isOnline && this.actionDevice.supportsRemoteUpdate &&
            this.actionDevice.deviceId !== DeviceIdentity.getDeviceId() && !this.requestingRemoteUpdate &&
            this.session !== null && !this.session.isDemo) {
            this.sheetRow('download', '远程更新', '', false, false, () => {
              this.confirmRemoteUpdate();
            })
          }
          this.sheetRow('trash', '移除设备', '', true, false, () => {
            this.removeDevice();
          })
        }
        .width('100%')
        .margin({ top: 14 })
        .borderRadius(C.radius)
        .backgroundColor(C.card(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })
        .clip(true)
      }
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 6, bottom: 16 })
  }

  @Builder
  tabPanels() {
    Swiper() {
      DevicesView({
        isDark: this.isDark,
        vpWidth: this.vpWidth,
        devices: this.devices,
        userName: this.session !== null ? this.session.displayName() : this.tr('访客'),
        avatarText: this.session !== null ? this.session.initial() : 'N',
        loading: this.loadingDevices,
        error: this.deviceError,
        onConnect: (device: Device) => this.connectDevice(device),
        onMore: (device: Device) => this.openActions(device),
        onAdd: () => router.pushUrl({ url: 'pages/AddDevicePage' }),
        onScan: () => router.pushUrl({ url: 'pages/QrScanPage' }),
        onHistory: () => {
          this.tab = 2;
        },
        onRefresh: () => {
          this.reload(true);
        },
        onLogin: () => this.goLogin(),
        onAccount: () => {
          this.tab = 3;
        }
      })

      QuickLaunchView({
        userId: this.session?.userId ?? '',
        isDark: this.isDark,
        vpWidth: this.vpWidth,
        apps: this.apps,
        devices: this.devices,
        loading: this.loadingApps,
        error: this.appError,
        onLaunch: (app: QuickApp) => this.launchApp(app),
        onRefresh: () => {
          this.reload(true);
        }
      })

      ConnectView({
        isDark: this.isDark,
        vpWidth: this.vpWidth,
        history: this.history,
        onConnect: (deviceId: string, accessCode: string, sameAccount: boolean, viewOnly: boolean) => {
          this.openSession(deviceId, this.tr('远程设备'), accessCode, sameAccount, viewOnly);
        },
        onScan: () => router.pushUrl({ url: 'pages/QrScanPage' }),
        onRemoveHistory: (entry: HistoryEntry) => this.removeHistory(entry),
        onClearHistory: () => {
          Store.clearHistory();
          this.history = [];
        }
      })

      MeView({
        isDark: this.isDark,
        vpWidth: this.vpWidth,
        session: this.session,
        deviceCount: this.devices.length,
        appCount: this.apps.length,
        themeLabel: this.themeLabel(),
        onLogin: () => this.goLogin(),
        onLogout: () => this.logout(),
        onSettings: () => router.pushUrl({ url: 'pages/SettingsPage' }),
        onAbout: () => router.pushUrl({ url: 'pages/AboutPage' }),
        onTheme: () => this.cycleTheme(),
        onHelp: () => this.showFeedback(),
        onScan: () => router.pushUrl({ url: 'pages/QrScanPage' }),
        onHost: () => router.pushUrl({ url: 'pages/HostPage' })
      })
    }
    .index(this.tab)
    .loop(false)
    .indicator(false)
    .disableSwipe(this.desktopMode())
    .cachedCount(1)
    .duration(240)
    .curve(Curve.Friction)
    .width('100%')
    .layoutWeight(1)
    .onChange((index: number) => {
      this.tab = index;
    })
  }

  @Builder
  mobileShell() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        this.tabPanels()
      }
      .width('100%')
      .height('100%')
      .padding({ bottom: this.dockReserve() })

      BottomDock({
        active: this.tab,
        isDark: this.isDark,
        vpWidth: this.vpWidth,
        bottomInset: this.bottomInset,
        onSelect: (index: number) => {
          this.tab = index;
        }
      })
    }
    .width('100%')
    .height('100%')
  }

  private isRail(): boolean {
    return this.sidebarCollapsed || this.vpWidth < 640;
  }

  private sideWidth(): number {
    if (this.sidebarCollapsed) {
      return Layout.RAIL_WIDTH;
    }
    return Layout.sidebarWidth(this.vpWidth);
  }

  private toggleSidebar(): void {
    if (this.vpWidth < 640) {
      return;
    }
    this.sidebarCollapsed = !this.sidebarCollapsed;
  }

  /** NavigationView-style item: accent indicator bar, icon and label. */
  @Builder
  sidebarItem(entry: ShellNav, index: number) {
    Row() {
      Row()
        .width(3)
        .height(16)
        .borderRadius(1.5)
        .backgroundColor(C.ink(this.isDark))
        .opacity(this.tab === index ? 1 : 0)
        .margin({ left: 2 })
        .animation({ duration: 150, curve: Curve.EaseOut })

      Row({ space: 10 }) {
        AppIcon({
          name: entry.icon,
          iconSize: 18,
          color: this.tab === index ? C.brandInk(this.isDark) : C.text2(this.isDark),
          strokeWidth: this.tab === index ? 1.9 : 1.6
        })

        if (!this.isRail()) {
          Text(this.tr(entry.label))
            .fontSize(14)
            .fontWeight(this.tab === index ? FontWeight.Medium : FontWeight.Normal)
            .fontColor(this.tab === index ? C.text(this.isDark) : C.text2(this.isDark))
            .maxLines(1)
        }
      }
      .layoutWeight(1)
      .height(38)
      .justifyContent(this.isRail() ? FlexAlign.Center : FlexAlign.Start)
      .padding({ left: this.isRail() ? 0 : 10, right: 8 })
      .margin({ left: 4, right: 6 })
      .borderRadius(C.radiusSmall)
      .backgroundColor(this.tab === index ? C.fillStrong(this.isDark) : Color.Transparent)
      .hoverEffect(HoverEffect.Highlight)
      .animation({ duration: 160, curve: Curve.EaseOut })
    }
    .width('100%')
    .height(40)
    .alignItems(VerticalAlign.Center)
    .onClick(() => this.onTabSelected(index))
  }

  @Builder
  sidebarFooterItem(icon: string, label: string, value: string, tap: () => void) {
    Row({ space: 12 }) {
      AppIcon({ name: icon, iconSize: 18, color: C.text2(this.isDark), strokeWidth: 1.7 })

      if (!this.isRail()) {
        Column({ space: 1 }) {
          Text(this.tr(label))
            .fontSize(14)
            .fontColor(C.text(this.isDark))
            .maxLines(1)
          if (value.length > 0) {
            Text(this.tr(value))
              .fontSize(11)
              .fontColor(C.text3(this.isDark))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height(44)
    .justifyContent(this.isRail() ? FlexAlign.Center : FlexAlign.Start)
    .padding({ left: this.isRail() ? 0 : 12, right: 10 })
    .borderRadius(C.radiusSmall)
    .hoverEffect(HoverEffect.Highlight)
    .onClick(tap)
  }

  @Builder
  desktopTitleBar() {
    Row({ space: 8 }) {
      Stack() {
        AppIcon({ name: 'menu', iconSize: 18, color: C.text2(this.isDark), strokeWidth: 1.7 })
      }
      .width(34)
      .height(34)
      .borderRadius(C.radiusSmall)
      .hoverEffect(HoverEffect.Highlight)
      .onClick(() => this.toggleSidebar())

      Row({ space: 8 }) {
        Image($r('app.media.nexa_logo'))
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .borderRadius(5)
        Text('NexaOsmium')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text(this.isDark))
      }

      Blank()

      if (this.session !== null) {
        Text(this.session.displayName())
          .fontSize(TextStyles.caption)
          .fontColor(C.text2(this.isDark))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .constraintSize({ maxWidth: 160 })
      }

      Stack() {
        Text(this.session !== null ? this.session.initial() : 'N')
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.brandInk(this.isDark))
      }
      .width(28)
      .height(28)
      .borderRadius(C.radius)
      .backgroundColor(C.inkSoft(this.isDark))
      .hoverEffect(HoverEffect.Highlight)
      .onClick(() => {
        this.tab = 3;
      })
    }
    .width('100%')
    .height(42 + Layout.topInset(this.vpWidth))
    .padding({ left: 8, right: 12, top: Layout.topInset(this.vpWidth) })
    .backgroundColor(C.bar(this.isDark))
    .border({ width: { bottom: 0.5 }, color: C.line(this.isDark) })
  }

  @Builder
  desktopShell() {
    Column() {
      this.desktopTitleBar()

      Row() {
        // WinUI NavigationView pane.
        Column() {
          Column({ space: 2 }) {
            ForEach(this.navEntries, (entry: ShellNav, index: number) => {
              this.sidebarItem(entry, index)
            }, (entry: ShellNav) => entry.label)
          }
          .width('100%')
          .margin({ top: 8 })

          Blank()

          Column({ space: 2 }) {
            Divider()
              .strokeWidth(0.5)
              .color(C.line(this.isDark))
              .margin({ bottom: 6 })

            this.sidebarFooterItem(this.isDark ? 'moon' : 'sun', '外观', this.themeLabel(), () => this.cycleTheme())
            this.sidebarFooterItem('settings', '设置', '', () => {
              router.pushUrl({ url: 'pages/SettingsPage' });
            })
          }
          .width('100%')
          .padding({ left: 6, right: 6, bottom: 2 })
        }
        .width(this.sideWidth())
        .height('100%')
        .padding({ top: 0, bottom: this.bottomInset })
        .backgroundColor(C.bar(this.isDark))
        .border({ width: { right: 0.5 }, color: C.line(this.isDark) })
        .animation({ duration: 240, curve: Curve.Friction })

        Column() {
          this.tabPanels()
        }
        .layoutWeight(1)
        .height('100%')
        .padding({ bottom: this.bottomInset })
      }
      .width('100%')
      .layoutWeight(1)
      .alignItems(VerticalAlign.Top)
    }
    .width('100%')
    .height('100%')
    .linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })

      if (!this.onboardingDone) {
        Onboarding({
          isDark: this.isDark,
          onDone: () => {
            this.onboardingDone = true;
            this.handlePendingShareLink();
          }
        })
      } else if (this.showLogin) {
        LoginView({
          isDark: this.isDark,
          onSuccess: (session: AccountSession) => this.onLoginSuccess(session)
        })
      } else if (this.desktopMode()) {
        this.desktopShell()
      } else {
        this.mobileShell()
      }
    }
    .width('100%')
    .height('100%')
    .bindSheet($$this.showActions, this.deviceSheet(), {
      height: 454,
      dragBar: true,
      showClose: false,
      keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
      backgroundColor: C.card(this.isDark),
      onDisappear: () => {
        this.showActions = false;
        this.renaming = false;
      }
    })
  }
}
