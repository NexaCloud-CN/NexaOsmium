import { common, Want } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { pasteboard } from '@kit.BasicServicesKit';
import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { DeviceForms, Layout } from '../common/Layout';
import { T, Languages } from '../common/I18n';
import { AccountSession, OAuthBindingsData, OAuthStartData } from '../models/Models';
import { PageHeader, SectionHeader, ToggleRow, ValueRow } from '../components/Basics';
import { OAuthBrandIcon } from '../components/OAuthBrands';
import { Store } from '../services/Store';
import { DeviceIdentity } from '../services/DeviceIdentity';
import { OsmiumApi } from '../services/OsmiumApi';

/**
 * Profile hub, matched to the Android client: one account card, then the
 * device, control and streaming groups. Every switch and value row writes to
 * the same preference store the session page reads.
 */
@Component
export struct MeView {
  @Link isDark: boolean;
  @Link @Watch('onSessionChanged') session: AccountSession | null;
  @Prop vpWidth: number = 360;
  @Prop deviceCount: number = 0;
  @Prop appCount: number = 0;
  @Prop themeLabel: string = '跟随系统';
  onLogin: () => void = () => {
  };
  onLogout: () => void = () => {
  };
  onSettings: () => void = () => {
  };
  onAbout: () => void = () => {
  };
  onTheme: () => void = () => {
  };
  onHelp: () => void = () => {
  };
  onScan: () => void = () => {
  };
  onHost: () => void = () => {
  };

  @StorageLink('haptics') haptics: boolean = true;
  @StorageLink('magnifier') magnifier: boolean = true;
  @StorageLink('mouseBar') mouseBar: boolean = true;
  @StorageLink('pinchZoom') pinchZoom: boolean = true;
  @StorageLink('autoKeyboard') autoIme: boolean = true;
  @StorageLink('controlMode') controlMode: string = '屏幕点控';
  @StorageLink('fps') fps: number = 60;
  @StorageLink('resolution') resolution: string = '1080p';
  @StorageLink('codec') codec: string = '自动';
  @StorageLink('lang') lang: string = 'zh-Hans';
  @StorageLink('host_allowed') hostAllowed: boolean = false;
  @StorageLink('deviceForm') deviceForm: string = 'phone';

  @State private accountOpen: boolean = false;

  // Linked third-party platforms (Google / QQ / WeChat).
  @State private oauthBindings: OAuthBindingsData | null = null;
  @State private oauthBindingsLoading: boolean = false;
  @State private oauthBindingsFailed: boolean = false;
  @State private oauthBindBusy: boolean = false;
  @State private oauthBindDialogVisible: boolean = false;
  @State private oauthBindProvider: string = '';
  @State private oauthUnbindVisible: boolean = false;
  @State private oauthUnbindProvider: string = '';
  @State private oauthUnbindSubmitting: boolean = false;
  private oauthPollTimer: number = -1;
  private oauthPolling: boolean = false;
  private oauthBindSession: OAuthStartData | null = null;
  private oauthLoadGeneration: number = 0;

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  aboutToAppear(): void {
    if (this.session !== null && !this.session.isDemo) {
      this.refreshOAuthBindings();
    }
  }

  aboutToDisappear(): void {
    this.stopOAuthBindPolling(true);
  }

  onSessionChanged(): void {
    this.oauthLoadGeneration = this.oauthLoadGeneration + 1;
    if (this.session === null || this.session.isDemo) {
      this.stopOAuthBindPolling(true);
      this.oauthBindings = null;
      this.oauthBindingsLoading = false;
      this.oauthBindingsFailed = false;
      this.oauthBindDialogVisible = false;
      this.oauthBindBusy = false;
      this.oauthUnbindVisible = false;
      this.oauthUnbindSubmitting = false;
      return;
    }
    this.oauthBindings = null;
    this.oauthBindingsFailed = false;
    this.refreshOAuthBindings();
  }

  private profileComplete(): boolean {
    return this.session !== null && !this.session.isDemo && this.session.ltoken.length > 0;
  }

  private oauthProviderLabel(provider: string): string {
    if (provider === 'google') {
      return 'Google';
    }
    if (provider === 'qq') {
      return 'QQ';
    }
    if (provider === 'wechat') {
      return this.tr('微信');
    }
    return provider;
  }

  private oauthTileTitle(provider: string): string {
    if (provider === 'google') {
      return this.tr('Google 账号');
    }
    if (provider === 'qq') {
      return this.tr('QQ 账号');
    }
    if (provider === 'wechat') {
      return this.tr('微信 账号');
    }
    return provider;
  }

  private oauthVisible(provider: string): boolean {
    const bindings = this.oauthBindings;
    return bindings !== null && bindings.isVisible(provider);
  }

  private oauthBound(provider: string): boolean {
    const bindings = this.oauthBindings;
    return bindings !== null && bindings.isBound(provider);
  }

  private oauthAvailable(provider: string): boolean {
    const bindings = this.oauthBindings;
    return bindings !== null && bindings.isAvailable(provider);
  }

  private oauthTileEnabled(provider: string): boolean {
    return this.profileComplete() && !this.oauthBindBusy && !this.oauthUnbindSubmitting &&
      (this.oauthBound(provider) || this.oauthAvailable(provider));
  }

  private oauthProviderList(): string[] {
    return ['google', 'qq', 'wechat'];
  }

  private oauthHasFollowingVisible(index: number): boolean {
    const list = this.oauthProviderList();
    for (let i = index + 1; i < list.length; i++) {
      if (this.oauthVisible(list[i])) {
        return true;
      }
    }
    return false;
  }

  private async refreshOAuthBindings(): Promise<void> {
    const current = this.session;
    if (current === null || current.isDemo) {
      return;
    }
    this.oauthLoadGeneration = this.oauthLoadGeneration + 1;
    const generation = this.oauthLoadGeneration;
    this.oauthBindingsLoading = true;
    this.oauthBindingsFailed = false;
    try {
      const outcome = await OsmiumApi.fetchOAuthBindings(current);
      if (generation !== this.oauthLoadGeneration) {
        return;
      }
      if (outcome.ok && outcome.bindings !== null) {
        this.oauthBindings = outcome.bindings;
        this.oauthBindingsFailed = false;
      } else {
        this.oauthBindingsFailed = true;
      }
    } catch (e) {
      if (generation === this.oauthLoadGeneration) {
        this.oauthBindingsFailed = true;
      }
    } finally {
      if (generation === this.oauthLoadGeneration) {
        this.oauthBindingsLoading = false;
      }
    }
  }

  private stopOAuthBindPolling(cancelRemote: boolean): void {
    if (this.oauthPollTimer >= 0) {
      clearInterval(this.oauthPollTimer);
      this.oauthPollTimer = -1;
    }
    this.oauthPolling = false;
    const session = this.oauthBindSession;
    this.oauthBindSession = null;
    if (cancelRemote && session !== null) {
      OsmiumApi.cancelOAuthLogin(session.state, session.pollSecret);
    }
  }

  private cancelOAuthBindFlow(): void {
    this.stopOAuthBindPolling(true);
    this.oauthBindDialogVisible = false;
    this.oauthBindBusy = false;
  }

  private async openOAuthUrl(url: string): Promise<boolean> {
    try {
      const context = getContext(this) as common.UIAbilityContext;
      const want: Want = {
        action: 'ohos.want.action.viewData',
        entities: ['entity.system.browsable'],
        uri: url
      };
      await context.startAbility(want);
      return true;
    } catch (e) {
      return false;
    }
  }

  private handleOAuthTileTap(provider: string): void {
    if (!this.profileComplete() || this.oauthBindBusy || this.oauthUnbindSubmitting || this.oauthBindings === null) {
      return;
    }
    if (this.oauthBound(provider)) {
      this.oauthUnbindProvider = provider;
      this.oauthUnbindSubmitting = false;
      this.oauthUnbindVisible = true;
      return;
    }
    if (this.oauthAvailable(provider)) {
      this.startOAuthBind(provider);
    }
  }

  private async startOAuthBind(provider: string): Promise<void> {
    if (this.oauthBindBusy || this.oauthUnbindSubmitting) {
      return;
    }
    const current = this.session;
    if (current === null || !this.profileComplete()) {
      return;
    }
    this.oauthBindBusy = true;
    this.oauthBindProvider = provider;
    const outcome = await OsmiumApi.startOAuthBind(current, provider);
    if (this.session !== current) {
      this.oauthBindBusy = false;
      return;
    }
    if (!outcome.ok || outcome.data === null || outcome.data.authorizeUrl.length === 0) {
      this.oauthBindBusy = false;
      this.showToast(outcome.message.length > 0 ? outcome.message : this.tr('发起绑定失败，请重试'));
      return;
    }
    const start = outcome.data;
    this.stopOAuthBindPolling(false);
    this.oauthBindSession = start;

    const opened = await this.openOAuthUrl(start.authorizeUrl);
    if (this.oauthBindSession !== start) {
      return;
    }
    if (!opened) {
      this.stopOAuthBindPolling(true);
      this.oauthBindBusy = false;
      this.showToast(this.tr('未能打开浏览器，请检查系统默认浏览器设置'));
      return;
    }
    this.oauthBindDialogVisible = true;
    const rawInterval = start.pollIntervalMs > 0 ? start.pollIntervalMs : 1200;
    const interval = rawInterval < 1000 ? 1000 : (rawInterval > 3000 ? 3000 : rawInterval);
    this.oauthPollTimer = setInterval(() => {
      this.pollOAuthBindOnce();
    }, interval);
  }

  private reopenOAuthBind(): void {
    const session = this.oauthBindSession;
    if (session === null || session.authorizeUrl.length === 0) {
      return;
    }
    this.openOAuthUrl(session.authorizeUrl).then((opened: boolean) => {
      if (!opened) {
        this.showToast(this.tr('未能打开浏览器，请检查系统默认浏览器设置'));
      }
    });
  }

  private async pollOAuthBindOnce(): Promise<void> {
    const start = this.oauthBindSession;
    if (start === null || this.oauthPolling) {
      return;
    }
    this.oauthPolling = true;
    try {
      const outcome = await OsmiumApi.pollOAuthStatus(start.pollUrl, start.pollSecret);
      if (this.oauthBindSession !== start) {
        return;
      }
      if (outcome.ok && outcome.data !== null) {
        if (outcome.data.state === 'completed' && outcome.data.bound) {
          this.stopOAuthBindPolling(false);
          const label = this.oauthProviderLabel(this.oauthBindProvider);
          this.oauthBindDialogVisible = false;
          this.oauthBindBusy = false;
          await this.refreshOAuthBindings();
          this.showToast(T.fl('已绑定 {0} 账号，之后可直接使用 {0} 登录', this.lang, label, label));
        }
        return;
      }
      if (outcome.httpStatus > 0) {
        this.stopOAuthBindPolling(false);
        const message = outcome.message.length > 0 ? outcome.message : this.tr('账号绑定未完成，请重试');
        this.oauthBindDialogVisible = false;
        this.oauthBindBusy = false;
        this.refreshOAuthBindings();
        this.showToast(message);
      }
    } finally {
      this.oauthPolling = false;
    }
  }

  private dismissOAuthUnbind(): void {
    if (this.oauthUnbindSubmitting) {
      return;
    }
    this.oauthUnbindVisible = false;
  }

  private async confirmOAuthUnbind(): Promise<void> {
    if (this.oauthUnbindSubmitting) {
      return;
    }
    const current = this.session;
    const provider = this.oauthUnbindProvider;
    if (current === null || provider.length === 0) {
      return;
    }
    const label = this.oauthProviderLabel(provider);
    this.oauthUnbindSubmitting = true;
    try {
      const result = await OsmiumApi.unbindOAuthProvider(current, provider);
      this.oauthUnbindSubmitting = false;
      this.oauthUnbindVisible = false;
      if (result.ok) {
        this.refreshOAuthBindings();
        this.showToast(T.fl('已解除 {0} 账号绑定', this.lang, label));
      } else {
        this.showToast(result.message.length > 0 ? result.message : this.tr('解除绑定失败'));
      }
    } catch (e) {
      this.oauthUnbindSubmitting = false;
      this.oauthUnbindVisible = false;
      this.showToast(this.tr('解除绑定失败'));
    }
  }

  private showToast(message: string): void {
    promptAction.showToast({ message: message, duration: 2000 });
  }

  private displayName(): string {
    if (this.session !== null) {
      return this.session.displayName();
    }
    return this.tr('未登录');
  }

  private maskEmail(raw: string): string {
    const at = raw.indexOf('@');
    if (at <= 0) {
      return raw;
    }
    const local = raw.substring(0, at);
    const domain = raw.substring(at + 1);
    const dot = domain.lastIndexOf('.');
    const host = dot > 0 ? domain.substring(0, dot) : domain;
    const suffix = dot > 0 ? domain.substring(dot) : '';
    const localHead = local.length <= 2 ? local.charAt(0) : local.substring(0, 2);
    const hostHead = host.length <= 2 ? host.charAt(0) : host.substring(0, 2);
    return localHead + '**@' + hostHead + '**' + suffix;
  }

  private emailText(): string {
    if (this.session !== null) {
      const email = this.session.email;
      if (email.length > 0) {
        return this.maskEmail(email);
      }
      return this.tr('已连接 NexaOsmium 账号');
    }
    return this.tr('登录后同步设备与快捷启动');
  }

  private languageLabel(): string {
    return Languages.all[Languages.indexOf(this.lang)].native;
  }

  private initial(): string {
    if (this.session !== null) {
      return this.session.initial();
    }
    return 'N';
  }

  private formLabel(): string {
    return this.tr(DeviceForms.find(this.deviceForm).label);
  }

  private cycleControlMode(): void {
    let next = '屏幕点控';
    if (this.controlMode === '屏幕点控') {
      next = '触控板';
    } else if (this.controlMode === '触控板') {
      next = '精细鼠标';
    }
    this.controlMode = next;
    Store.setString('controlMode', next);
  }

  private copyDeviceCode(): void {
    try {
      const data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, DeviceIdentity.getDeviceId());
      pasteboard.getSystemPasteboard().setData(data).then(() => {
        promptAction.showToast({ message: this.tr('设备码已复制'), duration: 1600 });
      }).catch(() => {
        promptAction.showToast({ message: this.tr('无法写入剪贴板'), duration: 1600 });
      });
    } catch (e) {
      promptAction.showToast({ message: this.tr('无法写入剪贴板'), duration: 1600 });
    }
  }

  @Builder
  accountCard() {
    Column() {
        Row({ space: 14 }) {
          Stack() {
            Text(this.initial())
              .fontSize(22)
              .fontWeight(FontWeight.Medium)
              .fontColor(C.text(this.isDark))
          }
          .width(54)
          .height(54)
          .borderRadius(12)
          .backgroundColor(C.fill(this.isDark))
          .border({ width: 0.6, color: C.line(this.isDark) })

          Column({ space: 4 }) {
            Text(this.displayName())
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.text(this.isDark))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')

            Text(this.emailText())
              .fontSize(TextStyles.caption)
              .fontColor(C.text3(this.isDark))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          if (this.session !== null) {
            AppIcon({
              name: this.accountOpen ? 'chevronUp' : 'chevronDown',
              iconSize: 18,
              color: C.text3(this.isDark),
              strokeWidth: 2
            })
          } else {
            Text(this.tr('登录'))
              .fontSize(TextStyles.body2)
              .fontWeight(FontWeight.Medium)
              .fontColor(C.inkFg(this.isDark))
              .padding({ left: 14, right: 14, top: 7, bottom: 7 })
              .borderRadius(6)
              .backgroundColor(C.ink(this.isDark))
          }
        }
        .width('100%')
        .padding({ left: 18, right: 16, top: 18, bottom: 18 })
        .onClick(() => {
          if (this.session === null) {
            this.onLogin();
          } else {
            this.accountOpen = !this.accountOpen;
          }
        })

        if (this.session !== null && !this.accountOpen) {
          Row({ space: 8 }) {
            Row({ space: 5 }) {
              AppIcon({ name: 'monitor', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 1.8 })
              Text(this.trfCount('{0} 台设备', this.deviceCount))
                .fontSize(TextStyles.tiny)
                .fontColor(C.text2(this.isDark))
            }
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .borderRadius(5)
            .backgroundColor(C.fill(this.isDark))

            Row({ space: 5 }) {
              AppIcon({ name: 'grid', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 1.8 })
              Text(this.trfCount('{0} 个快捷启动', this.appCount))
                .fontSize(TextStyles.tiny)
                .fontColor(C.text2(this.isDark))
            }
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .borderRadius(5)
            .backgroundColor(C.fill(this.isDark))
          }
          .width('100%')
          .padding({ left: 18, right: 16, bottom: 16 })
        }

        if (this.accountOpen) {
          Column() {
          Divider()
            .strokeWidth(0.5)
            .color(C.line(this.isDark))
            .margin({ left: 18, right: 16 })

          Row({ space: 12 }) {
            Stack() {
              AppIcon({ name: 'settings', iconSize: 17, color: C.text2(this.isDark), strokeWidth: 1.7 })
            }
            .width(34)
            .height(34)
            .borderRadius(8)
            .backgroundColor(C.fill(this.isDark))
            Text(this.tr('账户与安全'))
              .fontSize(TextStyles.body2)
              .fontColor(C.text(this.isDark))
              .layoutWeight(1)
            AppIcon({ name: 'chevronRight', iconSize: 16, color: C.text4(this.isDark), strokeWidth: 2 })
          }
          .width('100%')
          .height(52)
          .padding({ left: 18, right: 16 })
          .onClick(() => this.onSettings())

          Divider()
            .strokeWidth(0.5)
            .color(C.line(this.isDark))
            .margin({ left: 62, right: 16 })

          Row({ space: 12 }) {
            Stack() {
              AppIcon({ name: 'logout', iconSize: 17, color: C.red, strokeWidth: 1.7 })
            }
            .width(34)
            .height(34)
            .borderRadius(8)
            .backgroundColor(C.redSoft(this.isDark))
            Text(this.tr('退出登录'))
              .fontSize(TextStyles.body2)
              .fontColor(C.red)
              .layoutWeight(1)
          }
          .width('100%')
          .height(52)
          .padding({ left: 18, right: 16 })
          .onClick(() => this.onLogout())
          }
          .width('100%')
        }
      }
      .width('100%')
    .width('100%')
    .borderRadius(C.radius)
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.6, color: C.line(this.isDark) })
    .clip(true)
  }

  private trfCount(template: string, value: number): string {
    return T.fl(template, this.lang, value.toString());
  }

  @Builder
  oauthTile(provider: string) {
    Row({ space: 12 }) {
      Stack() {
        OAuthBrandIcon({ provider: provider, iconSize: 22 })
      }
      .width(28)
      .height(28)
      .opacity(this.oauthTileEnabled(provider) ? 1 : 0.45)

      Text(this.oauthTileTitle(provider))
        .fontSize(TextStyles.body)
        .fontColor(C.text(this.isDark))
        .opacity(this.oauthTileEnabled(provider) ? 1 : 0.55)
        .layoutWeight(1)

      Text(this.oauthBound(provider) ? this.tr('已绑定') : this.tr('去绑定'))
        .fontSize(TextStyles.body2)
        .fontColor(this.oauthBound(provider) ? C.text3(this.isDark) : C.text2(this.isDark))
        .opacity(this.oauthTileEnabled(provider) ? 1 : 0.45)
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      if (this.oauthTileEnabled(provider)) {
        this.handleOAuthTileTap(provider);
      }
    })
  }

  @Builder
  oauthPlatformsCard() {
    if (this.session !== null && !this.session.isDemo) {
      if (this.oauthBindings === null && (this.oauthBindingsLoading || this.oauthBindingsFailed)) {
        Row({ space: 12 }) {
          Stack() {
            AppIcon({ name: 'link', iconSize: 18, color: C.text2(this.isDark), strokeWidth: 1.8 })
          }
          .width(36)
          .height(36)
          .borderRadius(10)
          .backgroundColor(C.fill(this.isDark))

          Text(this.tr('第三方平台绑定'))
            .fontSize(TextStyles.body)
            .fontColor(C.text(this.isDark))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          Text(this.oauthBindingsFailed ? this.tr('点击重试') : this.tr('加载中…'))
            .fontSize(TextStyles.body2)
            .fontColor(this.oauthBindingsFailed ? C.text(this.isDark) : C.text3(this.isDark))
            .flexShrink(0)
            .margin({ left: 10 })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .margin({ top: 12 })
        .borderRadius(C.radius)
        .backgroundColor(C.card(this.isDark))
        .onClick(() => {
          if (this.oauthBindingsFailed) {
            this.refreshOAuthBindings();
          }
        })
      } else if (this.oauthBindings !== null && this.oauthBindings.hasAnyVisible()) {
        Column() {
          if (this.oauthVisible('google')) {
            this.oauthTile('google')
          }
          if (this.oauthVisible('qq')) {
            if (this.oauthVisible('google')) {
              Divider()
                .strokeWidth(0.5)
                .color(C.line(this.isDark))
                .margin({ left: 64, right: 16 })
            }
            this.oauthTile('qq')
          }
          if (this.oauthVisible('wechat')) {
            if (this.oauthVisible('google')) {
              Divider()
                .strokeWidth(0.5)
                .color(C.line(this.isDark))
                .margin({ left: 64, right: 16 })
            }
            this.oauthTile('wechat')
          }
        }
        .width('100%')
        .margin({ top: 12 })
        .borderRadius(C.radius)
        .backgroundColor(C.card(this.isDark))
        .border({ width: 0.8, color: C.line(this.isDark) })
        .clip(true)
      }
    }
  }

  @Builder
  oauthBindDialog() {
    Stack() {
      Column({ space: 10 }) {
        LoadingProgress()
          .width(30)
          .height(30)
          .color(C.text2(this.isDark))
          .margin({ bottom: 2 })

        Text(T.fl('绑定 {0} 账号', this.lang, this.oauthProviderLabel(this.oauthBindProvider)))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.text(this.isDark))
          .textAlign(TextAlign.Center)
          .width('100%')

        Text(T.fl('请在打开的浏览器中完成 {0} 账号授权', this.lang,
          this.oauthProviderLabel(this.oauthBindProvider)))
          .fontSize(TextStyles.body2)
          .fontColor(C.text(this.isDark))
          .textAlign(TextAlign.Center)
          .width('100%')

        Text(this.tr('授权完成后将自动返回应用并完成绑定'))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
          .textAlign(TextAlign.Center)
          .width('100%')

        Row({ space: 10 }) {
          Button(this.tr('取消'), { type: ButtonType.Normal })
            .layoutWeight(1)
            .height(44)
            .borderRadius(8)
            .fontSize(TextStyles.body2)
            .fontColor(C.text(this.isDark))
            .backgroundColor(C.fill(this.isDark))
            .onClick(() => this.cancelOAuthBindFlow())

          Button(this.tr('重新打开'), { type: ButtonType.Normal })
            .layoutWeight(1)
            .height(44)
            .borderRadius(8)
            .fontSize(TextStyles.body2)
            .fontColor(C.inkFg(this.isDark))
            .backgroundColor(C.ink(this.isDark))
            .onClick(() => this.reopenOAuthBind())
        }
        .width('100%')
        .margin({ top: 10 })
      }
      .width('100%')
      .padding(20)
      .borderRadius(14)
      .backgroundColor(C.card(this.isDark))
      .border({ width: 0.6, color: C.line(this.isDark) })
      .constraintSize({ maxWidth: 340 })
      .margin({ left: C.pagePadding, right: C.pagePadding })
      .onClick(() => {
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .backgroundColor('#66000000')
    .onClick(() => this.cancelOAuthBindFlow())
  }

  @Builder
  oauthUnbindDialog() {
    Stack() {
      Column({ space: 10 }) {
        Text(this.tr('解除账号绑定'))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.text(this.isDark))
          .textAlign(TextAlign.Center)
          .width('100%')

        Text(T.fl('确定要解除 {0} 账号的绑定吗？解除后将无法通过 {0} 登录当前账号。', this.lang,
          this.oauthProviderLabel(this.oauthUnbindProvider), this.oauthProviderLabel(this.oauthUnbindProvider)))
          .fontSize(TextStyles.body2)
          .fontColor(C.text2(this.isDark))
          .textAlign(TextAlign.Center)
          .width('100%')

        Row({ space: 10 }) {
          Button(this.tr('取消'), { type: ButtonType.Normal })
            .layoutWeight(1)
            .height(44)
            .borderRadius(8)
            .fontSize(TextStyles.body2)
            .fontColor(C.text(this.isDark))
            .backgroundColor(C.fill(this.isDark))
            .enabled(!this.oauthUnbindSubmitting)
            .opacity(this.oauthUnbindSubmitting ? 0.5 : 1)
            .onClick(() => this.dismissOAuthUnbind())

          Button(this.oauthUnbindSubmitting ? this.tr('处理中…') : this.tr('解绑'), { type: ButtonType.Normal })
            .layoutWeight(1)
            .height(44)
            .borderRadius(8)
            .fontSize(TextStyles.body2)
            .fontColor(C.red)
            .backgroundColor(C.redSoft(this.isDark))
            .enabled(!this.oauthUnbindSubmitting)
            .opacity(this.oauthUnbindSubmitting ? 0.5 : 1)
            .onClick(() => {
              this.confirmOAuthUnbind();
            })
        }
        .width('100%')
        .margin({ top: 10 })
      }
      .width('100%')
      .padding(20)
      .borderRadius(14)
      .backgroundColor(C.card(this.isDark))
      .border({ width: 0.6, color: C.line(this.isDark) })
      .constraintSize({ maxWidth: 340 })
      .margin({ left: C.pagePadding, right: C.pagePadding })
      .onClick(() => {
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .backgroundColor('#66000000')
    .onClick(() => this.dismissOAuthUnbind())
  }

  @Builder
  codeRow() {
    Column() {
      Row({ space: this.vpWidth < 560 ? 8 : 14 }) {
        AppIcon({ name: 'key', iconSize: 20, color: C.text2(this.isDark), strokeWidth: 1.8 })

        Text(this.tr('本机设备码'))
          .fontSize(TextStyles.body)
          .fontColor(C.text(this.isDark))
          .maxLines(1)
          .flexShrink(0)

        Text(DeviceIdentity.format(DeviceIdentity.getDeviceId()))
          .fontSize(TextStyles.body2)
          .fontColor(C.text3(this.isDark))
          .maxLines(1)
          .textAlign(TextAlign.End)
          .layoutWeight(1)

        if (this.vpWidth >= 560) {
          Stack() {
            AppIcon({ name: 'copy', iconSize: 17, color: C.text3(this.isDark), strokeWidth: 1.8 })
          }
          .width(32)
          .height(32)
          .onClick(() => this.copyDeviceCode())
        }

        AppIcon({ name: 'chevronRight', iconSize: 17, color: C.text4(this.isDark), strokeWidth: 2 })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 14 })
      .onClick(() => this.copyDeviceCode())

      Divider()
        .strokeWidth(0.5)
        .color(C.line(this.isDark))
        .margin({ left: 50, right: 16 })
    }
    .width('100%')
  }

  @Builder
  controlModeRow() {
    Column() {
      Row({ space: 14 }) {
        AppIcon({ name: 'mouse', iconSize: 20, color: C.text2(this.isDark), strokeWidth: 1.8 })

        Text(this.tr('默认操控方式'))
          .fontSize(TextStyles.body)
          .fontColor(C.text(this.isDark))
          .layoutWeight(1)

        Text(this.tr(this.controlMode))
          .fontSize(TextStyles.body2)
          .fontColor(C.text3(this.isDark))

        Column({ space: 2 }) {
          AppIcon({ name: 'chevronUp', iconSize: 11, color: C.text4(this.isDark), strokeWidth: 2.2 })
          AppIcon({ name: 'chevronDown', iconSize: 11, color: C.text4(this.isDark), strokeWidth: 2.2 })
        }
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 14 })
      .onClick(() => this.cycleControlMode())

      Divider()
        .strokeWidth(0.5)
        .color(C.line(this.isDark))
        .margin({ left: 50, right: 16 })
    }
    .width('100%')
  }

  @Builder
  scanAction() {
    Stack() {
      AppIcon({ name: 'qr', iconSize: 21, color: C.text(this.isDark), strokeWidth: 1.8 })
    }
    .width(40)
    .height(40)
    .margin({ right: 2 })
    .onClick(() => this.onScan())
  }

  build() {
    Stack() {
      Column() {
        PageHeader({
          title: '我的',
          isDark: this.isDark,
          vpWidth: this.vpWidth,
          topInset: Layout.topInset(this.vpWidth),
          trailing: (): void => {
            this.scanAction()
          }
        })

        Scroll() {
          Row() {
            Column() {
              this.accountCard()

              this.oauthPlatformsCard()

            // ---- This device -------------------------------------------------
            SectionHeader({ title: '本机', isDark: this.isDark })
              .margin({ top: 24 })

            Column() {
              this.codeRow()
              ValueRow({
                icon: 'devices',
                title: '鸿蒙被控',
                value: this.tr(this.hostAllowed ? '已开启' : '未开启'),
                isDark: this.isDark,
                onTap: () => this.onHost()
              })
              ValueRow({
                icon: 'monitor',
                title: '本机名称',
                value: DeviceIdentity.getDeviceName(),
                isDark: this.isDark,
                showDivider: false,
                onTap: () => this.onSettings()
              })
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .clip(true)

            // ---- Controls ----------------------------------------------------
            SectionHeader({ title: '操控', isDark: this.isDark })
              .margin({ top: 24 })

            Column() {
              this.controlModeRow()
              ToggleRow({
                icon: 'search',
                title: '精细放大镜',
                isOn: this.magnifier,
                isDark: this.isDark,
                onToggle: (value: boolean) => {
                  this.magnifier = value;
                  Store.setBool('magnifier', value);
                }
              })
              ToggleRow({
                icon: 'mouse',
                title: '精细鼠标底部栏',
                isOn: this.mouseBar,
                isDark: this.isDark,
                onToggle: (value: boolean) => {
                  this.mouseBar = value;
                  Store.setBool('mouseBar', value);
                }
              })
              ToggleRow({
                icon: 'expand',
                title: '双指缩放',
                isOn: this.pinchZoom,
                isDark: this.isDark,
                onToggle: (value: boolean) => {
                  this.pinchZoom = value;
                  Store.setBool('pinchZoom', value);
                }
              })
              ToggleRow({
                icon: 'keyboard',
                title: '自动唤起输入法',
                isOn: this.autoIme,
                isDark: this.isDark,
                onToggle: (value: boolean) => {
                  this.autoIme = value;
                  Store.setBool('autoKeyboard', value);
                }
              })
              ToggleRow({
                icon: 'volume',
                title: '触觉反馈',
                isOn: this.haptics,
                isDark: this.isDark,
                showDivider: false,
                onToggle: (value: boolean) => {
                  this.haptics = value;
                  Store.setBool('haptics', value);
                }
              })
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .clip(true)

            // ---- Picture & performance ----------------------------------------
            SectionHeader({ title: '画面与性能', isDark: this.isDark })
              .margin({ top: 24 })

            Column() {
              ValueRow({
                icon: 'video',
                title: '串流分辨率上限',
                value: this.resolution,
                isDark: this.isDark,
                onTap: () => this.onSettings()
              })
              ValueRow({
                icon: 'timer',
                title: '帧率上限',
                value: Math.round(this.fps).toString() + ' FPS',
                isDark: this.isDark,
                onTap: () => this.onSettings()
              })
              ValueRow({
                icon: 'code',
                title: '视频编码',
                value: this.codec,
                isDark: this.isDark,
                onTap: () => this.onSettings()
              })
              ValueRow({
                icon: 'palette',
                title: '外观与主题',
                value: this.themeLabel,
                isDark: this.isDark,
                onTap: () => this.onTheme()
              })
              ValueRow({
                icon: 'translate',
                title: '语言',
                value: this.languageLabel(),
                isDark: this.isDark,
                showDivider: false,
                onTap: () => router.pushUrl({ url: 'pages/LanguagePage' })
              })
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .clip(true)

            // ---- More ----------------------------------------------------------
            SectionHeader({ title: '更多', isDark: this.isDark })
              .margin({ top: 24 })

            Column() {
              ValueRow({
                icon: this.deviceForm === 'pc' || this.deviceForm === 'foldpc' ? 'monitor' :
                  (this.deviceForm === 'tablet' ? 'tablet' : 'phone'),
                title: '设备形态',
                value: this.formLabel(),
                isDark: this.isDark,
                onTap: () => this.onSettings()
              })
              ValueRow({
                icon: 'info',
                title: '关于 NexaOsmium',
                value: 'v1.1.0',
                isDark: this.isDark,
                onTap: () => this.onAbout()
              })
              ValueRow({
                icon: 'help',
                title: '帮助与反馈',
                isDark: this.isDark,
                onTap: () => this.onHelp()
              })
              ValueRow({
                icon: 'code',
                title: '开源许可',
                value: 'Noncommercial 1.0',
                isDark: this.isDark,
                showDivider: false,
                onTap: () => this.onAbout()
              })
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .clip(true)

            Text('NexaOsmium for HarmonyOS · v1.1.0')
              .fontSize(TextStyles.tiny)
              .fontColor(C.text4(this.isDark))
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 18 })

            Text(this.tr('本项目为 SinoFlare NorthStar Initiative 扶持项目'))
              .fontSize(10)
              .fontColor(C.text4(this.isDark))
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 4 })

            Column()
              .width('100%')
              .height(124)
          }
          .width('100%')
          .constraintSize({ maxWidth: Layout.formMax(this.vpWidth) })
          .padding({ left: C.pagePadding, right: C.pagePadding, top: 12 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.Top)
      .width('100%')
      .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })

      if (this.oauthBindDialogVisible) {
        this.oauthBindDialog()
      }
      if (this.oauthUnbindVisible) {
        this.oauthUnbindDialog()
      }
    }
    .width('100%')
    .height('100%')
  }
}
