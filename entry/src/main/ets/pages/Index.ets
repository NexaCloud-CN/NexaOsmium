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
import { AppLock, LockCheck } from '../services/AppLock';
import { PinPad } from '../components/PinPad';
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
  @State locked: boolean = false;
  @State lockPin: string = '';
  @State lockError: string = '';
  @State lockBusy: boolean = false;
  @State lockRemaining: number = AppLock.MAX_ATTEMPTS;
  @State lockSeconds: number = 0;

  private lastReload: number = 0;
  private lockTicker: number = -1;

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
  }

  aboutToDisappear(): void {
    this.stopLockTicker();
  }

  private bindWindowSize(): void {
    const context = getContext(this) as common.UIAbilityContext;
    window.getLastWindow(context).then((win: window.Window) => {
      const rect = win.getWindowProperties().windowRect;
      this.vpWidth = px2vp(rect.width);
      this.syncBottomInset(win);
      win.on('windowSizeChange', (size: window.Size) => {
        this.vpWidth = px2vp(size.width);
        this.syncBottomInset(win);
      });
    }).catch(() => {
    });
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
    return 54 + this.bottomInset + 12;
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
    this.syncSystemBars();
  }

  private syncSystemBars(): void {
    const context = getContext(this) as common.UIAbilityContext;
    SystemBars.apply(context, this.showLogin || this.isDark);
  }

  private bootstrap(): void {
    this.locked = AppLock.isEnabled();
    if (this.locked) {
      const state = AppLock.status();
      this.lockRemaining = state.remainingAttempts;
      this.lockSeconds = state.lockedSeconds;
      if (this.lockSeconds > 0) {
        this.lockError = this.trf('尝试次数过多，请 {0} 秒后再试', this.lockSeconds.toString());
      }
      this.startLockTicker();
    }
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
          this.openExternal('https://github.com/NexaCloud-CN/NexaOsmium/issues');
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
  }

  private startLockTicker(): void {
    if (this.lockTicker >= 0) {
      return;
    }
    this.lockTicker = setInterval(() => {
      if (this.lockSeconds > 0) {
        this.lockSeconds = this.lockSeconds - 1;
        if (this.lockSeconds === 0) {
          this.lockError = '';
          const state = AppLock.status();
          this.lockRemaining = state.remainingAttempts;
        } else {
          this.lockError = this.trf('尝试次数过多，请 {0} 秒后再试', this.lockSeconds.toString());
        }
      }
    }, 1000);
  }

  private stopLockTicker(): void {
    if (this.lockTicker >= 0) {
      clearInterval(this.lockTicker);
      this.lockTicker = -1;
    }
  }

  private addLockDigit(digit: string): void {
    if (this.lockBusy || this.lockSeconds > 0 || this.lockPin.length >= AppLock.PIN_LENGTH) {
      return;
    }
    this.lockPin = this.lockPin + digit;
    this.lockError = '';
    if (this.lockPin.length === AppLock.PIN_LENGTH) {
      this.submitLock();
    }
  }

  private removeLockDigit(): void {
    if (this.lockBusy) {
      return;
    }
    this.lockPin = this.lockPin.slice(0, Math.max(0, this.lockPin.length - 1));
  }

  private async submitLock(): Promise<void> {
    if (this.lockBusy || this.lockSeconds > 0) {
      return;
    }
    this.lockBusy = true;
    try {
      const result: LockCheck = await AppLock.verify(this.lockPin);
      if (result.ok) {
        this.locked = false;
        this.lockPin = '';
        this.lockError = '';
        this.lockSeconds = 0;
        this.stopLockTicker();
        this.syncSystemBars();
      } else {
        this.lockPin = '';
        if (result.lockedSeconds > 0) {
          this.lockSeconds = result.lockedSeconds;
          this.lockError = this.trf('尝试次数过多，请 {0} 秒后再试', this.lockSeconds.toString());
          this.startLockTicker();
        } else {
          this.lockRemaining = result.remainingAttempts;
          this.lockError = this.trf('密码错误，还可尝试 {0} 次', this.lockRemaining.toString());
        }
      }
    } catch (e) {
      this.lockPin = '';
      this.lockError = this.tr('密码错误，请重试');
    } finally {
      this.lockBusy = false;
    }
  }

  private forgotPin(): void {
    AlertDialog.show({
      title: this.tr('忘记密码？'),
      message: this.tr('应用锁密码无法找回。为避免绕过应用锁，请卸载并重新安装 NexaOsmium；本机登录状态与设置将被清除。'),
      autoCancel: true,
      primaryButton: {
        value: this.tr('知道了'),
        action: () => {
        }
      }
    });
  }

  private desktopMode(): boolean {
    return DeviceForms.isDesktop(this.deviceForm);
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
  lockScreen() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })

      Scroll() {
        Column() {
          Image($r('app.media.nexa_logo'))
            .width(58)
            .height(58)
            .objectFit(ImageFit.Contain)
            .borderRadius(16)

          Text(this.tr('输入密码'))
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.text(this.isDark))
            .letterSpacing(-0.2)
            .margin({ top: 16 })

          Row({ space: 6 }) {
            AppIcon({ name: 'lock', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 2 })
            Text(this.tr('NexaOsmium 已锁定'))
              .fontSize(TextStyles.body2)
              .fontColor(C.text3(this.isDark))
          }
          .margin({ top: 6 })

          Row({ space: 18 }) {
            ForEach([0, 1, 2, 3], (index: number) => {
              Stack()
                .width(14)
                .height(14)
                .borderRadius(7)
                .backgroundColor(index < this.lockPin.length ? C.text(this.isDark) : Color.Transparent)
                .border({
                  width: index < this.lockPin.length ? 0 : 1.3,
                  color: index < this.lockPin.length ? C.text(this.isDark) : C.text4(this.isDark)
                })
            }, (index: number) => index.toString())
          }
          .justifyContent(FlexAlign.Center)
          .margin({ top: 28 })

          Text(this.lockError.length > 0 ? this.lockError : ' ')
            .fontSize(TextStyles.caption)
            .fontColor(this.lockError.length > 0 ? C.red : Color.Transparent)
            .height(20)
            .margin({ top: 12 })

          if (this.lockSeconds === 0 && this.lockError.length === 0 && this.lockRemaining < AppLock.MAX_ATTEMPTS) {
            Text(this.trf('还可尝试 {0} 次', this.lockRemaining.toString()))
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
              .margin({ top: 2 })
          }

          PinPad({
            isDark: this.isDark,
            inputEnabled: !this.lockBusy && this.lockSeconds === 0,
            onDigit: (digit: string) => this.addLockDigit(digit),
            onDelete: () => this.removeLockDigit()
          })
            .margin({ top: 8 })

          Text(this.tr('忘记密码？'))
            .fontSize(TextStyles.caption)
            .fontColor(C.text3(this.isDark))
            .padding({ left: 16, right: 16, top: 10, bottom: 10 })
            .margin({ top: 10 })
            .onClick(() => this.forgotPin())
        }
        .width('100%')
        .constraintSize({ maxWidth: Layout.formMax(this.vpWidth), minHeight: '100%' })
        .padding({
          left: 24,
          right: 24,
          top: Layout.topInset(this.vpWidth) + 24,
          bottom: 24
        })
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
    .linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })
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
          Column({ space: 2 }) {
            Text(this.tr('连接到设备'))
              .fontSize(15.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(C.inkFg(this.isDark))
              .letterSpacing(0.2)
            Text(this.tr('开始远程桌面或游戏串流'))
              .fontSize(11.5)
              .fontColor(C.inkFg(this.isDark))
              .opacity(0.62)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          AppIcon({ name: 'arrowRight', iconSize: 18, color: C.inkFg(this.isDark), strokeWidth: 2 })
        }
        .width('100%')
        .height(62)
        .padding({ left: 18, right: 16 })
        .borderRadius(10)
        .backgroundColor(C.ink(this.isDark))
        .onClick(() => {
          this.showActions = false;
          this.connectDevice(this.actionDevice);
        })

        // Secondary actions grouped on a single quiet surface.
        Column() {
          this.sheetRow('edit', '重命名设备', '仅修改本账号中的显示名称', false, true, () => {
            this.renaming = true;
          })
          if (this.actionDevice.allowRemotePower) {
            this.sheetRow('power', this.actionDevice.isOnline ? '远程关机' : '远程开机',
              '通过主机端执行电源操作', false, false, () => {
                this.powerDevice();
              })
          }
          if (this.actionDevice.isOnline && this.actionDevice.supportsRemoteUpdate &&
            this.actionDevice.deviceId !== DeviceIdentity.getDeviceId() && !this.requestingRemoteUpdate &&
            this.session !== null && !this.session.isDemo) {
            this.sheetRow('download', '远程更新', '检查并安装最新可用版本', false, false, () => {
              this.confirmRemoteUpdate();
            })
          }
          this.sheetRow('trash', '移除设备', '从账号设备列表中删除', true, false, () => {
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
    .disableSwipe(false)
    .cachedCount(1)
    .duration(250)
    .curve(Curve.EaseOut)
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

  @Builder
  sidebarItem(entry: ShellNav, index: number) {
    Row({ space: this.vpWidth < 560 ? 0 : 10 }) {
      if (this.vpWidth >= 560) {
        Row()
          .width(2.5)
          .height(16)
          .borderRadius(1)
          .backgroundColor(C.text(this.isDark))
          .opacity(this.tab === index ? 1 : 0)
      }

      Row({ space: 10 }) {
        Stack() {
          AppIcon({
            name: entry.icon,
            iconSize: 19,
            color: this.tab === index ? C.text(this.isDark) : C.text3(this.isDark),
            strokeWidth: this.tab === index ? 2 : 1.7
          })
        }
        .width(36)
        .height(36)
        .borderRadius(8)
        .backgroundColor(this.tab === index ? C.fill(this.isDark) : Color.Transparent)

        if (this.vpWidth >= 560) {
          Column({ space: 1 }) {
            Text(this.tr(entry.label))
              .fontSize(TextStyles.body2)
              .fontWeight(this.tab === index ? FontWeight.Medium : FontWeight.Normal)
              .fontColor(this.tab === index ? C.text(this.isDark) : C.text2(this.isDark))
            Text(this.tr(entry.hint))
              .fontSize(10)
              .fontColor(C.text3(this.isDark))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
      }
      .layoutWeight(this.vpWidth >= 560 ? 1 : 0)
      .justifyContent(this.vpWidth >= 560 ? FlexAlign.Start : FlexAlign.Center)
    }
    .width('100%')
    .height(52)
    .padding({ left: this.vpWidth >= 560 ? 2 : 0, right: this.vpWidth >= 560 ? 6 : 0 })
    .justifyContent(this.vpWidth < 560 ? FlexAlign.Center : FlexAlign.Start)
    .onClick(() => this.onTabSelected(index))
  }

  @Builder
  desktopShell() {
    Column() {
      // Slim title bar: mark, wordmark, current section and account control.
      Row({ space: 10 }) {
        Image($r('app.media.nexa_logo'))
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .borderRadius(7)
        Text('NexaOsmium')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.text(this.isDark))
          .letterSpacing(0.3)
        Row()
          .width(1)
          .height(13)
          .backgroundColor(C.lineStrong(this.isDark))
          .margin({ left: 4, right: 4 })
        Text(this.tr(this.navEntries[this.tab].label))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
        Blank()
        Text(this.formLabel())
          .fontSize(10)
          .fontColor(C.text3(this.isDark))
          .padding({ left: 9, right: 9, top: 3, bottom: 3 })
          .borderRadius(8)
          .backgroundColor(C.fill(this.isDark))
        Stack() {
          Text(this.session !== null ? this.session.initial() : 'N')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.text(this.isDark))
        }
        .width(26)
        .height(26)
        .borderRadius(13)
        .backgroundColor(C.fill(this.isDark))
        .border({ width: 0.6, color: C.lineStrong(this.isDark) })
        .onClick(() => {
          this.tab = 3;
        })
      }
      .width('100%')
      .height(46 + Layout.topInset(this.vpWidth))
      .padding({
        left: this.vpWidth < 560 ? 12 : 18,
        right: this.vpWidth < 560 ? 12 : 18,
        top: Layout.topInset(this.vpWidth)
      })
      .backgroundColor(C.bar(this.isDark))
      .border({ width: { bottom: 0.5 }, color: C.line(this.isDark) })

      Row() {
        Column() {
          Column({ space: 2 }) {
            if (this.vpWidth < 560) {
              Image($r('app.media.nexa_logo'))
                .width(38)
                .height(38)
                .objectFit(ImageFit.Contain)
                .borderRadius(11)
                .margin({ top: 8, bottom: 14 })
            } else {
              Row({ space: 10 }) {
                Image($r('app.media.nexa_logo'))
                  .width(32)
                  .height(32)
                  .objectFit(ImageFit.Contain)
                  .borderRadius(9)
                Column({ space: 1 }) {
                  Text('NexaOsmium')
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(C.text(this.isDark))
                    .letterSpacing(0.2)
                  Text(this.tr('远程桌面与游戏串流'))
                    .fontSize(10)
                    .fontColor(C.text3(this.isDark))
                }
                .alignItems(HorizontalAlign.Start)
              }
              .width('100%')
              .padding({ left: 6, right: 6, top: 6, bottom: 16 })
            }
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)

          Column({ space: 4 }) {
            ForEach(this.navEntries, (entry: ShellNav, index: number) => {
              this.sidebarItem(entry, index)
            }, (entry: ShellNav) => entry.label)
          }
          .width('100%')

          Blank()

          if (this.vpWidth < 560) {
            Column({ space: 10 }) {
              Stack() {
                AppIcon({ name: 'palette', iconSize: 18, color: C.text2(this.isDark), strokeWidth: 1.8 })
              }
              .width(40)
              .height(40)
              .borderRadius(12)
              .backgroundColor(C.fill(this.isDark))
              .onClick(() => this.cycleTheme())

              Stack() {
                AppIcon({ name: 'settings', iconSize: 18, color: C.text2(this.isDark), strokeWidth: 1.8 })
              }
              .width(40)
              .height(40)
              .borderRadius(12)
              .backgroundColor(C.fill(this.isDark))
              .onClick(() => router.pushUrl({ url: 'pages/SettingsPage' }))
            }
            .width('100%')
            .padding({ bottom: 8 })
            .alignItems(HorizontalAlign.Center)
          } else {
            Column({ space: 2 }) {
              Divider()
                .strokeWidth(0.5)
                .color(C.line(this.isDark))
                .margin({ bottom: 8 })

              Row({ space: 10 }) {
                Stack() {
                  AppIcon({ name: 'palette', iconSize: 17, color: C.text2(this.isDark), strokeWidth: 1.8 })
                }
                .width(34)
                .height(34)
                .borderRadius(10)
                .backgroundColor(C.fill(this.isDark))
                Column({ space: 1 }) {
                  Text(this.tr('外观'))
                    .fontSize(TextStyles.caption)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(C.text(this.isDark))
                  Text(this.themeLabel())
                    .fontSize(10)
                    .fontColor(C.text3(this.isDark))
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 6, right: 6, top: 6, bottom: 6 })
              .borderRadius(12)
              .onClick(() => this.cycleTheme())

              Row({ space: 10 }) {
                Stack() {
                  AppIcon({ name: 'settings', iconSize: 17, color: C.text2(this.isDark), strokeWidth: 1.8 })
                }
                .width(34)
                .height(34)
                .borderRadius(10)
                .backgroundColor(C.fill(this.isDark))
                Column({ space: 1 }) {
                  Text(this.tr('设置'))
                    .fontSize(TextStyles.caption)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(C.text(this.isDark))
                  Text(this.tr('设备形态') + ' · ' + this.formLabel())
                    .fontSize(10)
                    .fontColor(C.text3(this.isDark))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 6, right: 6, top: 6, bottom: 6 })
              .borderRadius(12)
              .onClick(() => router.pushUrl({ url: 'pages/SettingsPage' }))
            }
            .width('100%')
            .padding({ left: 2, right: 2, bottom: 6 })
          }
        }
        .width(Layout.sidebarWidth(this.vpWidth))
        .height('100%')
        .padding({
          left: this.vpWidth < 560 ? 8 : 14,
          right: this.vpWidth < 560 ? 8 : 14,
          top: this.vpWidth < 560 ? 8 : 14,
          bottom: 12 + this.bottomInset
        })
        .backgroundColor(C.card(this.isDark))

        Row()
          .width(1)
          .height('100%')
          .backgroundColor(C.line(this.isDark))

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

      if (this.locked) {
        this.lockScreen()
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
