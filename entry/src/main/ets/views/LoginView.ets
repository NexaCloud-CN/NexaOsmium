import { common, Want } from '@kit.AbilityKit';
import { webview } from '@kit.ArkWeb';
import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { T } from '../common/I18n';
import {
  AccountSession,
  ChallengeInfo,
  ChallengeOutcome,
  CodeOutcome,
  LoginOutcome,
  OAuthProvidersData,
  OAuthStartData,
  RecoveryChannel,
  RecoveryLookupOutcome,
  RegisterConfig
} from '../models/Models';
import { DeviceIdentity } from '../services/DeviceIdentity';
import { OsmiumApi } from '../services/OsmiumApi';
import { Store } from '../services/Store';
import { OAuthBrandIcon } from '../components/OAuthBrands';

const POLL_INTERVAL: number = 5000;
const LONG_POLL_THRESHOLD: number = 11000;

/** Rounded input row with a leading symbol and a slotted TextInput. */
@Component
struct InputShell {
  @Prop icon: string = 'mail';
  @Prop isDark: boolean = false;
  @BuilderParam content: () => void = this.empty;

  @Builder
  empty() {
  }

  build() {
    Row({ space: 10 }) {
      AppIcon({ name: this.icon, iconSize: 17, color: C.text3(this.isDark), strokeWidth: 1.8 })
      this.content()
    }
    .width('100%')
    .height(44)
    .padding({ left: 12, right: 10 })
    .borderRadius(C.radiusSmall)
    .backgroundColor(C.fill(this.isDark))
    .border({ width: 0.8, color: C.lineStrong(this.isDark) })
  }
}

/**
 * Account entry surface.
 *
 * Everything here talks to the real Osmium account API: password / login-key
 * sign-in, registration with e-mail verification, two-factor verification,
 * password recovery by lookup + channel code, and the captcha challenge web
 * flow. It is a port of the account flows in the Android client.
 */
@Component
export struct LoginView {
  @Prop isDark: boolean = false;
  onSuccess: (session: AccountSession) => void = () => {
  };

  @State pageWidth: number = 360;
  @State authTab: string = 'login';
  @State loginMode: string = 'password';
  @State loading: boolean = false;
  @State error: string = '';
  @State notice: string = '';
  @StorageLink('lang') lang: string = 'zh-Hans';

  // Password sign-in.
  @State email: string = '';
  @State password: string = '';
  @State showPassword: boolean = false;

  // Login-key sign-in.
  @State loginKey: string = '';

  // Registration.
  @State regEmail: string = '';
  @State regUsername: string = '';
  @State regPassword: string = '';
  @State regConfirm: string = '';
  @State regCode: string = '';
  @State regCooldown: number = 0;
  @State regSending: boolean = false;
  @State regEnabled: boolean = true;
  @State regVerifyEmail: boolean = true;

  // Two-factor overlay.
  @State twoFaToken: string = '';
  @State twoFaCode: string = '';
  @State twoFaError: string = '';
  @State twoFaBusy: boolean = false;

  // Password recovery.
  @State recOpen: boolean = false;
  @State recStep: number = 0;
  @State recEmail: string = '';
  @State recToken: string = '';
  @State recChannels: RecoveryChannel[] = [];
  @State recChannelIdx: number = 0;
  @State recConfirmEmail: string = '';
  @State recCode: string = '';
  @State recNewPassword: string = '';
  @State recConfirmPassword: string = '';
  @State recCooldown: number = 0;
  @State recBusy: boolean = false;
  @State recSending: boolean = false;
  @State recError: string = '';

  // Captcha challenge overlay.
  @State challenge: ChallengeInfo | null = null;
  @State challengeError: string = '';
  @State captchaLoading: boolean = true;
  @State waiting: boolean = false;

  // Third-party OAuth sign-in (WeChat / QQ / Google).
  @State private oauthProviders: OAuthProvidersData = new OAuthProvidersData();
  @State private oauthProvidersLoading: boolean = true;
  @State private oauthProvidersFailed: boolean = false;
  @State private oauthBusy: boolean = false;
  @State private oauthDialogVisible: boolean = false;
  @State private oauthProvider: string = '';
  private oauthSession: OAuthStartData | null = null;
  private oauthPollTimer: number = -1;
  private oauthPolling: boolean = false;

  private controller: webview.WebviewController = new webview.WebviewController();
  private pollTimer: number = -1;
  private pollingChallenge: ChallengeInfo | null = null;
  private resultNotificationReceived: boolean = false;
  private challengePurpose: string = 'login';
  private challengeEmail: string = '';
  private pendingTwoFaToken: string = '';
  private regTimer: number = -1;
  private recTimer: number = -1;

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  private trf(key: string, a: string, b: string = '', c: string = ''): string {
    return T.fl(key, this.lang, a, b, c);
  }

  aboutToAppear(): void {
    this.loadRegisterConfig();
    this.loadOAuthProviders();
  }

  aboutToDisappear(): void {
    this.stopPolling();
    this.stopOAuthPolling(true);
    this.challenge = null;
    if (this.regTimer >= 0) {
      clearInterval(this.regTimer);
      this.regTimer = -1;
    }
    if (this.recTimer >= 0) {
      clearInterval(this.recTimer);
      this.recTimer = -1;
    }
  }

  private async loadRegisterConfig(): Promise<void> {
    const config: RegisterConfig = await OsmiumApi.registrationConfig();
    this.regEnabled = config.enabled;
    this.regVerifyEmail = config.verifyEmail;
  }

  private validEmail(value: string): boolean {
    const email = value.trim();
    return email.indexOf('@') > 0 && email.indexOf('.') > email.indexOf('@') + 1;
  }

  private applySession(session: AccountSession): void {
    Store.saveSession(session);
    this.loading = false;
    this.onSuccess(session);
  }

  private switchTab(tab: string): void {
    if (this.loading) {
      return;
    }
    this.authTab = tab;
    this.error = '';
    this.notice = '';
  }

  private startRegCooldown(): void {
    this.regCooldown = 60;
    if (this.regTimer >= 0) {
      clearInterval(this.regTimer);
    }
    this.regTimer = setInterval(() => {
      if (this.regCooldown > 0) {
        this.regCooldown = this.regCooldown - 1;
      }
      if (this.regCooldown <= 0 && this.regTimer >= 0) {
        clearInterval(this.regTimer);
        this.regTimer = -1;
      }
    }, 1000);
  }

  private startRecCooldown(): void {
    this.recCooldown = 60;
    if (this.recTimer >= 0) {
      clearInterval(this.recTimer);
    }
    this.recTimer = setInterval(() => {
      if (this.recCooldown > 0) {
        this.recCooldown = this.recCooldown - 1;
      }
      if (this.recCooldown <= 0 && this.recTimer >= 0) {
        clearInterval(this.recTimer);
        this.recTimer = -1;
      }
    }, 1000);
  }

  // ---- Sign-in ------------------------------------------------------------

  private async submitLogin(): Promise<void> {
    if (this.loading) {
      return;
    }
    this.error = '';
    this.notice = '';
    if (this.loginMode === 'key') {
      if (this.loginKey.trim().length < 8) {
        this.error = '请输入有效的登录密钥';
        return;
      }
      this.loading = true;
      const keyOutcome = await OsmiumApi.loginWithKey(
        this.loginKey,
        DeviceIdentity.getDeviceId(),
        DeviceIdentity.getDeviceName(),
        DeviceIdentity.osVersion(),
        DeviceIdentity.getDeviceSecret()
      );
      this.applyLoginOutcome(keyOutcome, '');
      return;
    }
    const email = this.email.trim().toLowerCase();
    if (!this.validEmail(email)) {
      this.error = '请输入有效的邮箱地址';
      return;
    }
    if (this.password.length < 4) {
      this.error = '密码至少需要 4 位字符';
      return;
    }
    this.loading = true;
    const outcome = await OsmiumApi.login(
      email,
      this.password,
      DeviceIdentity.getDeviceId(),
      DeviceIdentity.getDeviceName(),
      DeviceIdentity.osVersion(),
      DeviceIdentity.getDeviceSecret()
    );
    this.applyLoginOutcome(outcome, email);
  }

  private applyLoginOutcome(outcome: LoginOutcome, email: string): void {
    this.loading = false;
    if (outcome.ok && outcome.session !== null) {
      this.applySession(outcome.session);
      return;
    }
    if (outcome.need2fa && outcome.twoFaToken.length > 0) {
      this.openTwoFa(outcome.twoFaToken, outcome.message);
      return;
    }
    if (outcome.challenge !== null) {
      this.openChallenge(outcome.challenge, 'login', email);
      return;
    }
    this.error = outcome.message.length > 0 ? outcome.message : '登录失败，请检查账号或密码';
  }

  private openTwoFa(token: string, message: string): void {
    this.twoFaToken = token;
    this.twoFaCode = '';
    this.twoFaError = message.length > 0 ? message : '';
    this.twoFaBusy = false;
    this.loading = false;
  }

  private closeTwoFa(): void {
    if (this.twoFaBusy) {
      return;
    }
    this.twoFaToken = '';
    this.twoFaCode = '';
    this.twoFaError = '';
  }

  private async submitTwoFa(): Promise<void> {
    if (this.twoFaBusy || this.twoFaToken.length === 0) {
      return;
    }
    const digits = this.twoFaCode.replace(/[^0-9]/g, '');
    if (digits.length !== 6) {
      this.twoFaError = '请输入 6 位身份验证器验证码';
      return;
    }
    this.twoFaBusy = true;
    this.twoFaError = '';
    try {
      const outcome = await OsmiumApi.verifyTwoFa(this.twoFaToken, digits);
      if (outcome.ok && outcome.session !== null) {
        this.twoFaBusy = false;
        this.twoFaToken = '';
        this.twoFaCode = '';
        this.applySession(outcome.session);
        return;
      }
      if (outcome.challenge !== null) {
        this.pendingTwoFaToken = this.twoFaToken;
        this.twoFaBusy = false;
        this.twoFaToken = '';
        this.twoFaCode = '';
        this.openChallenge(outcome.challenge, 'twofa', '');
        return;
      }
      if (outcome.need2fa && outcome.twoFaToken.length > 0) {
        this.twoFaToken = outcome.twoFaToken;
        this.twoFaCode = '';
      }
      this.twoFaError = outcome.message.length > 0 ? outcome.message : '验证码不正确，请重试';
    } catch (e) {
      this.twoFaError = '验证失败，请稍后重试';
    } finally {
      this.twoFaBusy = false;
    }
  }

  // ---- Registration -------------------------------------------------------

  private async sendRegCode(): Promise<void> {
    if (this.regSending || this.regCooldown > 0) {
      return;
    }
    const email = this.regEmail.trim().toLowerCase();
    if (!this.validEmail(email)) {
      this.error = '请输入有效的邮箱地址';
      return;
    }
    this.error = '';
    this.regSending = true;
    const outcome: CodeOutcome = await OsmiumApi.startRegisterSendCode(email);
    this.regSending = false;
    if (outcome.challenge !== null) {
      this.openChallenge(outcome.challenge, 'sendcode', email);
      return;
    }
    if (outcome.ok) {
      this.startRegCooldown();
      this.notice = '验证码已发送至邮箱';
      return;
    }
    this.error = outcome.message.length > 0 ? outcome.message : '验证码发送失败，请稍后重试';
  }

  private async submitRegister(): Promise<void> {
    if (this.loading) {
      return;
    }
    this.error = '';
    this.notice = '';
    if (!this.regEnabled) {
      this.error = '当前暂未开放注册';
      return;
    }
    const email = this.regEmail.trim().toLowerCase();
    if (!this.validEmail(email)) {
      this.error = '请输入有效的邮箱地址';
      return;
    }
    if (this.regPassword.length < 8) {
      this.error = '密码至少需要 8 位字符';
      return;
    }
    if (this.regPassword !== this.regConfirm) {
      this.error = '两次输入的密码不一致';
      return;
    }
    if (this.regVerifyEmail && this.regCode.trim().length === 0) {
      this.error = '请输入邮箱验证码';
      return;
    }
    const username = this.regUsername.trim().length > 0 ? this.regUsername.trim() : email.split('@')[0];
    this.loading = true;
    const outcome = await OsmiumApi.completeRegister(
      email,
      this.regCode.trim(),
      this.regPassword,
      username,
      DeviceIdentity.getDeviceId(),
      DeviceIdentity.getDeviceName(),
      DeviceIdentity.osVersion(),
      DeviceIdentity.getDeviceSecret()
    );
    this.applyLoginOutcome(outcome, email);
  }

  // ---- Password recovery --------------------------------------------------

  private openRecovery(): void {
    this.recOpen = true;
    this.recStep = 0;
    this.recError = '';
    this.recEmail = this.email.trim();
    this.recToken = '';
    this.recChannels = [];
    this.recChannelIdx = 0;
    this.recConfirmEmail = '';
    this.recCode = '';
    this.recNewPassword = '';
    this.recConfirmPassword = '';
    this.recCooldown = 0;
    this.error = '';
    this.notice = '';
  }

  private closeRecovery(): void {
    this.recOpen = false;
    this.recError = '';
  }

  private async lookupRecovery(): Promise<void> {
    if (this.recBusy) {
      return;
    }
    const email = this.recEmail.trim().toLowerCase();
    if (!this.validEmail(email)) {
      this.recError = '请输入有效的邮箱地址';
      return;
    }
    this.recBusy = true;
    this.recError = '';
    try {
      const outcome: RecoveryLookupOutcome = await OsmiumApi.lookupRecovery(email);
      if (outcome.ok) {
        this.recToken = outcome.token;
        this.recChannels = outcome.channels;
        this.recChannelIdx = 0;
        this.recConfirmEmail = '';
        this.recCode = '';
        this.recNewPassword = '';
        this.recConfirmPassword = '';
        this.recCooldown = 0;
        this.recStep = 1;
      } else {
        this.recError = outcome.message.length > 0 ? outcome.message : '未找到该账号';
      }
    } finally {
      this.recBusy = false;
    }
  }

  private selectedRecoveryChannel(): RecoveryChannel | null {
    if (this.recChannels.length === 0) {
      return null;
    }
    const index = this.recChannelIdx >= 0 && this.recChannelIdx < this.recChannels.length ? this.recChannelIdx : 0;
    return this.recChannels[index];
  }

  private async sendRecoveryCode(): Promise<void> {
    if (this.recSending || this.recCooldown > 0 || this.recBusy) {
      return;
    }
    const channel = this.selectedRecoveryChannel();
    if (channel === null || this.recToken.length === 0) {
      this.recStep = 0;
      this.recError = '验证已过期，请重新查找账号';
      return;
    }
    const confirmEmail = this.recConfirmEmail.trim().toLowerCase();
    if (!this.validEmail(confirmEmail)) {
      this.recError = '请输入完整邮箱以确认';
      return;
    }
    this.recError = '';
    this.recSending = true;
    const outcome: CodeOutcome = await OsmiumApi.sendResetCode(this.recToken, channel.channel, confirmEmail);
    this.recSending = false;
    if (outcome.challenge !== null) {
      this.openChallenge(outcome.challenge, 'recovery', confirmEmail);
      return;
    }
    if (outcome.ok) {
      this.startRecCooldown();
      this.recError = '';
      this.notice = '验证码已发送至邮箱';
      return;
    }
    this.recError = outcome.message.length > 0 ? outcome.message : '验证码发送失败，请稍后重试';
  }

  private async submitRecovery(): Promise<void> {
    if (this.recBusy) {
      return;
    }
    const channel = this.selectedRecoveryChannel();
    if (channel === null || this.recToken.length === 0) {
      this.recStep = 0;
      this.recError = '验证已过期，请重新查找账号';
      return;
    }
    const confirmEmail = this.recConfirmEmail.trim().toLowerCase();
    if (!this.validEmail(confirmEmail)) {
      this.recError = '请输入完整邮箱以确认';
      return;
    }
    if (this.recCode.trim().length === 0) {
      this.recError = '请输入邮箱验证码';
      return;
    }
    if (this.recNewPassword.length < 8) {
      this.recError = '密码至少需要 8 位字符';
      return;
    }
    if (this.recNewPassword !== this.recConfirmPassword) {
      this.recError = '两次输入的密码不一致';
      return;
    }
    this.recBusy = true;
    this.recError = '';
    try {
      const result = await OsmiumApi.confirmResetPassword(
        this.recToken,
        channel.channel,
        confirmEmail,
        this.recCode.trim(),
        this.recNewPassword
      );
      if (result.ok) {
        this.recOpen = false;
        this.authTab = 'login';
        this.loginMode = 'password';
        this.email = confirmEmail;
        this.password = '';
        this.error = '';
        this.notice = '密码已重置，请使用新密码登录';
      } else {
        this.recError = result.message.length > 0 ? result.message : '密码重置失败，请稍后重试';
      }
    } finally {
      this.recBusy = false;
    }
  }

  // ---- Captcha challenge --------------------------------------------------

  private openChallenge(challenge: ChallengeInfo, purpose: string, email: string): void {
    this.challengePurpose = purpose;
    this.challengeEmail = email;
    this.challenge = challenge;
    this.challengeError = '';
    this.captchaLoading = true;
    this.waiting = true;
    this.resultNotificationReceived = false;
    this.pollOnce();
  }

  private schedulePoll(delay: number): void {
    this.cancelPollTimer();
    this.pollTimer = setTimeout(() => {
      this.pollTimer = -1;
      this.pollOnce();
    }, delay);
  }

  private cancelPollTimer(): void {
    if (this.pollTimer >= 0) {
      clearTimeout(this.pollTimer);
      this.pollTimer = -1;
    }
  }

  private stopPolling(): void {
    this.cancelPollTimer();
    this.waiting = false;
  }

  private onResultNavigation(target: string): boolean {
    if (!target.startsWith(OsmiumApi.baseUrl() + '/api/auth/result?')) {
      return false;
    }
    if (!this.resultNotificationReceived && this.challenge !== null && this.waiting) {
      this.resultNotificationReceived = true;
      this.schedulePoll(0);
    }
    return true;
  }

  private async pollOnce(): Promise<void> {
    const challenge = this.challenge;
    if (challenge === null || this.pollingChallenge === challenge || !this.waiting) {
      return;
    }
    if (Math.floor(Date.now() / 1000) - challenge.receivedAt > challenge.expiresIn + 30) {
      this.stopPolling();
      this.challengeError = this.tr('安全验证已超时，请关闭后重试');
      return;
    }
    this.pollingChallenge = challenge;
    const started = Date.now();
    const notifiedBeforeRequest = this.resultNotificationReceived;
    const outcome: ChallengeOutcome = await OsmiumApi.pollChallenge(challenge, this.challengeEmail);
    if (this.pollingChallenge === challenge) {
      this.pollingChallenge = null;
    }
    if (this.challenge !== challenge || !this.waiting) {
      return;
    }
    if (outcome.ok && outcome.session !== null) {
      const session = outcome.session;
      this.stopPolling();
      this.closeChallenge();
      if (this.challengePurpose === 'twofa') {
        this.pendingTwoFaToken = '';
      }
      this.applySession(session);
      return;
    }
    if (outcome.need2fa && outcome.twoFaToken.length > 0) {
      this.stopPolling();
      this.closeChallenge();
      this.openTwoFa(outcome.twoFaToken, outcome.message);
      return;
    }
    if (outcome.pending) {
      this.challengeError = '';
      this.schedulePoll(
        (!notifiedBeforeRequest && this.resultNotificationReceived) ||
        Date.now() - started >= LONG_POLL_THRESHOLD ? 0 : POLL_INTERVAL);
      return;
    }
    if (outcome.networkError) {
      this.challengeError = this.tr(outcome.message) + this.tr('，正在重试');
      this.schedulePoll(POLL_INTERVAL);
      return;
    }
    this.closeChallenge();
    if (outcome.verified) {
      if (this.challengePurpose === 'sendcode') {
        this.startRegCooldown();
        this.notice = '验证码已发送至邮箱';
      } else if (this.challengePurpose === 'recovery') {
        this.startRecCooldown();
        this.notice = '验证码已发送至邮箱';
      } else if (this.challengePurpose === 'twofa') {
        // The challenge finished without issuing a session; let the user retry.
        this.error = outcome.message.length > 0 ? outcome.message : '验证已通过，请重新登录';
      } else {
        this.error = outcome.message.length > 0 ? outcome.message : '安全验证已通过，但未获取到登录令牌';
      }
      return;
    }
    if (this.challengePurpose === 'recovery') {
      this.recError = outcome.message;
    } else if (this.challengePurpose === 'twofa') {
      this.openTwoFa(this.pendingTwoFaToken, outcome.message);
    } else {
      this.error = outcome.message;
    }
  }

  private closeChallenge(): void {
    this.stopPolling();
    this.challenge = null;
    this.challengeError = '';
    this.pollingChallenge = null;
    try {
      this.controller.stop();
    } catch (_) {
    }
  }

  private openInBrowser(): void {
    const challenge = this.challenge;
    if (challenge === null) {
      return;
    }
    const context = getContext(this) as common.UIAbilityContext;
    const want: Want = {
      action: 'ohos.want.action.viewData',
      entities: ['entity.system.browsable'],
      uri: challenge.captchaUrl
    };
    context.startAbility(want).catch(() => {
      this.challengeError = this.tr('无法打开浏览器，请在本页完成验证');
    });
  }

  // ---- Third-party OAuth sign-in -----------------------------------------

  private async loadOAuthProviders(): Promise<void> {
    this.oauthProvidersLoading = true;
    this.oauthProvidersFailed = false;
    this.oauthProviders = new OAuthProvidersData();
    try {
      const outcome = await OsmiumApi.fetchOAuthProviders();
      if (outcome.ok) {
        this.oauthProviders = outcome.providers;
        this.oauthProvidersFailed = false;
      } else {
        this.oauthProviders = new OAuthProvidersData();
        this.oauthProvidersFailed = true;
      }
    } catch (e) {
      this.oauthProviders = new OAuthProvidersData();
      this.oauthProvidersFailed = true;
    } finally {
      this.oauthProvidersLoading = false;
    }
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

  private oauthEnabled(): boolean {
    return !this.loading && !this.oauthBusy && !this.oauthProvidersLoading && !this.oauthProvidersFailed;
  }

  private stopOAuthPolling(cancelRemote: boolean): void {
    if (this.oauthPollTimer >= 0) {
      clearInterval(this.oauthPollTimer);
      this.oauthPollTimer = -1;
    }
    this.oauthPolling = false;
    const session = this.oauthSession;
    this.oauthSession = null;
    if (cancelRemote && session !== null) {
      OsmiumApi.cancelOAuthLogin(session.state, session.pollSecret);
    }
  }

  private cancelOAuthFlow(): void {
    this.stopOAuthPolling(true);
    this.oauthDialogVisible = false;
    this.oauthBusy = false;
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

  private async startOAuthLogin(provider: string): Promise<void> {
    if (!this.oauthEnabled() || !this.oauthProviders.isAvailable(provider)) {
      return;
    }
    this.error = '';
    this.notice = '';
    this.oauthBusy = true;
    this.oauthProvider = provider;
    const outcome = await OsmiumApi.startOAuthLogin(
      provider,
      DeviceIdentity.getDeviceId(),
      DeviceIdentity.getDeviceName(),
      DeviceIdentity.osVersion(),
      DeviceIdentity.getDeviceSecret()
    );
    if (!outcome.ok || outcome.data === null || outcome.data.authorizeUrl.length === 0) {
      this.oauthBusy = false;
      this.error = outcome.message.length > 0 ? outcome.message : '发起登录失败，请重试';
      return;
    }
    const session = outcome.data;
    this.stopOAuthPolling(false);
    this.oauthSession = session;

    const opened = await this.openOAuthUrl(session.authorizeUrl);
    if (this.oauthSession !== session) {
      return;
    }
    if (!opened) {
      this.stopOAuthPolling(true);
      this.oauthBusy = false;
      this.error = '未能打开浏览器，请检查系统默认浏览器设置';
      return;
    }
    this.oauthDialogVisible = true;
    const rawInterval = session.pollIntervalMs > 0 ? session.pollIntervalMs : 1200;
    const interval = rawInterval < 1000 ? 1000 : (rawInterval > 3000 ? 3000 : rawInterval);
    this.oauthPollTimer = setInterval(() => {
      this.pollOAuthOnce();
    }, interval);
  }

  private reopenOAuthLogin(): void {
    const session = this.oauthSession;
    if (session === null || session.authorizeUrl.length === 0) {
      return;
    }
    this.openOAuthUrl(session.authorizeUrl).then((opened: boolean) => {
      if (!opened) {
        this.error = '未能打开浏览器，请检查系统默认浏览器设置';
      }
    });
  }

  private async pollOAuthOnce(): Promise<void> {
    const session = this.oauthSession;
    if (session === null || this.oauthPolling) {
      return;
    }
    this.oauthPolling = true;
    try {
      const outcome = await OsmiumApi.pollOAuthStatus(session.pollUrl, session.pollSecret);
      if (this.oauthSession !== session) {
        return;
      }
      if (outcome.ok && outcome.data !== null) {
        const status = outcome.data;
        if (status.state === 'two_fa_required' && status.twoFaToken.length > 0) {
          const token = status.twoFaToken;
          this.stopOAuthPolling(false);
          this.oauthDialogVisible = false;
          this.oauthBusy = false;
          this.openTwoFa(token, '');
          return;
        }
        if (status.state === 'completed' && status.session !== null && !status.session.isDemo &&
          status.session.stoken.length > 0 && status.session.ltoken.length > 0) {
          const completed = status.session;
          this.stopOAuthPolling(false);
          this.oauthDialogVisible = false;
          this.oauthBusy = false;
          this.applySession(completed);
        }
        return;
      }
      if (outcome.httpStatus > 0) {
        this.stopOAuthPolling(false);
        this.oauthDialogVisible = false;
        this.oauthBusy = false;
        this.error = outcome.message.length > 0 ? outcome.message : '登录授权未完成，请重试';
      }
    } finally {
      this.oauthPolling = false;
    }
  }

  // ---- UI -----------------------------------------------------------------

  private pageMax(): number {
    return this.pageWidth >= 900 ? 500 : 460;
  }

  @Builder
  brandHeader() {
    Row({ space: 12 }) {
      Image($r('app.media.nexa_logo'))
        .width(46)
        .height(46)
        .objectFit(ImageFit.Contain)
        .borderRadius(12)

      Column({ space: 2 }) {
        Text('NexaOsmium')
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.text(this.isDark))
          .letterSpacing(0.2)
        Text(this.tr('远程桌面与游戏串流'))
          .fontSize(TextStyles.tiny)
          .fontColor(C.text3(this.isDark))
      }
      .alignItems(HorizontalAlign.Start)

      Blank()
    }
    .width('100%')
    .padding({ top: 4 })
  }

  @Builder
  segmentTabs() {
    Row({ space: 4 }) {
      Text(this.tr('登录'))
        .fontSize(TextStyles.body2)
        .fontWeight(this.authTab === 'login' ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.authTab === 'login' ? C.brandInk(this.isDark) : C.text3(this.isDark))
        .textAlign(TextAlign.Center)
        .layoutWeight(1)
        .height(38)
        .borderRadius(6)
        .backgroundColor(this.authTab === 'login' ? C.card(this.isDark) : Color.Transparent)
        .hoverEffect(HoverEffect.Highlight)
        .onClick(() => this.switchTab('login'))

      Text(this.tr('注册'))
        .fontSize(TextStyles.body2)
        .fontWeight(this.authTab === 'register' ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.authTab === 'register' ? C.brandInk(this.isDark) : C.text3(this.isDark))
        .textAlign(TextAlign.Center)
        .layoutWeight(1)
        .height(38)
        .borderRadius(6)
        .backgroundColor(this.authTab === 'register' ? C.card(this.isDark) : Color.Transparent)
        .hoverEffect(HoverEffect.Highlight)
        .onClick(() => this.switchTab('register'))
    }
    .width('100%')
    .padding(3)
    .margin({ top: 20 })
    .borderRadius(C.radiusSmall)
    .backgroundColor(C.fill(this.isDark))
  }

  @Builder
  oauthCircle(provider: string) {
    Stack() {
      OAuthBrandIcon({
        provider: provider,
        iconSize: provider === 'wechat' ? 26 : (provider === 'qq' ? 24 : 23),
        white: provider === 'wechat'
      })
    }
    .width(46)
    .height(46)
    .borderRadius(23)
    .backgroundColor(provider === 'wechat' ? '#07C160' : C.card(this.isDark))
    .border({
      width: provider === 'wechat' ? 0 : 1,
      color: provider === 'wechat' ? '#07C160' : C.lineStrong(this.isDark)
    })
    .hoverEffect(HoverEffect.Highlight)
    .opacity(this.oauthEnabled() ? 1 : 0.45)
    .onClick(() => {
      if (this.oauthEnabled() && this.oauthProviders.isAvailable(provider)) {
        this.startOAuthLogin(provider);
      }
    })
  }

  @Builder
  oauthSection() {
    if (!this.oauthProvidersLoading && !this.oauthProvidersFailed && this.oauthProviders.hasAny()) {
      Column({ space: 12 }) {
        Text(this.tr('其他登录方式'))
          .fontSize(TextStyles.tiny)
          .fontColor(C.text3(this.isDark))

        Row({ space: 22 }) {
          if (this.oauthProviders.wechat) {
            this.oauthCircle('wechat')
          }
          if (this.oauthProviders.qq) {
            this.oauthCircle('qq')
          }
          if (this.oauthProviders.google) {
            this.oauthCircle('google')
          }
        }
        .justifyContent(FlexAlign.Center)
        .width('100%')
      }
      .width('100%')
      .margin({ top: 24 })
    }
  }

  @Builder
  oauthDialog() {
    Stack() {
      Column({ space: 10 }) {
        LoadingProgress()
          .width(30)
          .height(30)
          .color(C.text2(this.isDark))
          .margin({ bottom: 2 })

        Text(T.fl('使用 {0} 登录', this.lang, this.oauthProviderLabel(this.oauthProvider)))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.text(this.isDark))
          .textAlign(TextAlign.Center)
          .width('100%')

        Text(T.fl('请在浏览器中完成 {0} 登录授权，完成后将自动返回 Osmium。', this.lang,
          this.oauthProviderLabel(this.oauthProvider)))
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
            .onClick(() => this.cancelOAuthFlow())

          Button(this.tr('重新打开'), { type: ButtonType.Normal })
            .layoutWeight(1)
            .height(44)
            .borderRadius(8)
            .fontSize(TextStyles.body2)
            .fontColor(C.inkFg(this.isDark))
            .backgroundColor(C.ink(this.isDark))
            .onClick(() => this.reopenOAuthLogin())
        }
        .width('100%')
        .margin({ top: 10 })
      }
      .width('100%')
      .padding(20)
      .borderRadius(C.radius)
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
    .onClick(() => this.cancelOAuthFlow())
  }

  @Builder
  messageBanner() {
    if (this.error.length > 0) {
      Row({ space: 7 }) {
        AppIcon({ name: 'alert', iconSize: 14, color: C.red, strokeWidth: 1.9 })
        Text(this.tr(this.error))
          .fontSize(TextStyles.caption)
          .fontColor(C.text2(this.isDark))
          .lineHeight(18)
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .borderRadius(8)
      .backgroundColor(C.fill(this.isDark))
      .border({ width: 0.6, color: C.line(this.isDark) })
      .margin({ top: 12 })
    }
    if (this.notice.length > 0) {
      Row({ space: 7 }) {
        AppIcon({ name: 'checkCircle', iconSize: 14, color: C.green, strokeWidth: 1.9 })
        Text(this.tr(this.notice))
          .fontSize(TextStyles.caption)
          .fontColor(C.text2(this.isDark))
          .lineHeight(18)
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .borderRadius(8)
      .backgroundColor(C.fill(this.isDark))
      .border({ width: 0.6, color: C.line(this.isDark) })
      .margin({ top: 12 })
    }
  }

  @Builder
  primaryButton(label: string, busyLabel: string, busy: boolean, action: () => void) {
    Row({ space: 8 }) {
      if (busy) {
        LoadingProgress()
          .width(18)
          .height(18)
          .color(C.inkFg(this.isDark))
      }
      Text(busy ? this.tr(busyLabel) : this.tr(label))
        .fontSize(TextStyles.body)
        .fontWeight(FontWeight.Medium)
        .fontColor(C.inkFg(this.isDark))
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height(46)
    .borderRadius(C.radiusSmall)
    .backgroundColor(C.ink(this.isDark))
    .opacity(busy ? 0.75 : 1)
    .margin({ top: 18 })
    .hoverEffect(HoverEffect.Highlight)
    .onClick(action)
  }

  @Builder
  passwordLoginForm() {
    Column() {
      Text(this.tr('登录'))
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(C.text(this.isDark))
        .width('100%')
        .margin({ top: 24 })

      Text(this.tr('登录后同步设备与快捷启动'))
        .fontSize(TextStyles.caption)
        .fontColor(C.text3(this.isDark))
        .lineHeight(19)
        .width('100%')
        .margin({ top: 6, bottom: 18 })

      if (this.loginMode === 'key') {
        Column({ space: 10 }) {
          InputShell({ icon: 'key', isDark: this.isDark }) {
            TextInput({ placeholder: this.tr('输入登录密钥'), text: this.loginKey })
              .placeholderColor(C.text3(this.isDark))
              .fontColor(C.text(this.isDark))
              .fontSize(TextStyles.body2)
              .backgroundColor(Color.Transparent)
              .padding(0)
              .height(44)
              .layoutWeight(1)
              .type(InputType.Password)
              .enterKeyType(EnterKeyType.Done)
              .onChange((value: string) => {
                this.loginKey = value;
                this.error = '';
              })
              .onSubmit(() => {
                this.submitLogin();
              })
          }

          Row({ space: 7 }) {
            AppIcon({ name: 'info', iconSize: 13, color: C.text3(this.isDark), strokeWidth: 1.9 })
            Text(this.tr('登录密钥仅用于登录，不会保存在云端'))
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
              .layoutWeight(1)
          }
          .width('100%')
          .padding({ left: 2, right: 2 })
        }
        .width('100%')
      } else {
        Column({ space: 10 }) {
          InputShell({ icon: 'mail', isDark: this.isDark }) {
            TextInput({ placeholder: this.tr('邮箱'), text: this.email })
              .placeholderColor(C.text3(this.isDark))
              .fontColor(C.text(this.isDark))
              .fontSize(TextStyles.body2)
              .backgroundColor(Color.Transparent)
              .padding(0)
              .height(44)
              .layoutWeight(1)
              .type(InputType.Email)
              .enterKeyType(EnterKeyType.Next)
              .onChange((value: string) => {
                this.email = value;
                this.error = '';
              })
          }

          InputShell({ icon: 'lock', isDark: this.isDark }) {
            TextInput({ placeholder: this.tr('密码'), text: this.password })
              .placeholderColor(C.text3(this.isDark))
              .fontColor(C.text(this.isDark))
              .fontSize(TextStyles.body2)
              .backgroundColor(Color.Transparent)
              .padding(0)
              .height(44)
              .layoutWeight(1)
              .type(this.showPassword ? InputType.Normal : InputType.Password)
              .showPasswordIcon(false)
              .enterKeyType(EnterKeyType.Done)
              .onChange((value: string) => {
                this.password = value;
                this.error = '';
              })
              .onSubmit(() => {
                this.submitLogin();
              })
            Stack() {
              AppIcon({
                name: this.showPassword ? 'eyeOff' : 'eye',
                iconSize: 17,
                color: C.text3(this.isDark),
                strokeWidth: 1.8
              })
            }
            .width(30)
            .height(38)
            .onClick(() => {
              this.showPassword = !this.showPassword;
            })
          }
        }
        .width('100%')
      }

      this.messageBanner()

      this.primaryButton('登录', '登录中…', this.loading, () => this.submitLogin())

      Row() {
        Text(this.tr('使用登录密钥'))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
          .padding({ top: 8, bottom: 8 })
          .onClick(() => {
            this.loginMode = this.loginMode === 'key' ? 'password' : 'key';
            this.error = '';
          })

        Blank()

        Text(this.tr('忘记密码？'))
          .fontSize(TextStyles.caption)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text(this.isDark))
          .padding({ top: 8, bottom: 8 })
          .onClick(() => this.openRecovery())
      }
      .width('100%')
      .margin({ top: 8 })
    }
    .width('100%')
  }

  @Builder
  registerForm() {
    Column() {
      Text(this.tr('注册'))
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(C.text(this.isDark))
        .width('100%')
        .margin({ top: 24 })

      Text(this.tr('注册后会自动登录'))
        .fontSize(TextStyles.caption)
        .fontColor(C.text3(this.isDark))
        .lineHeight(19)
        .width('100%')
        .margin({ top: 6, bottom: 16 })

      if (!this.regEnabled) {
        Column({ space: 10 }) {
          Stack() {
            AppIcon({ name: 'info', iconSize: 20, color: C.text2(this.isDark), strokeWidth: 1.8 })
          }
          .width(42)
          .height(42)
          .borderRadius(8)
          .backgroundColor(C.fill(this.isDark))

          Text(this.tr('当前暂未开放注册，请稍后再试或直接登录'))
            .fontSize(TextStyles.body2)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.text(this.isDark))
            .textAlign(TextAlign.Center)
            .width('100%')

          if (this.oauthProviders.hasAny()) {
            Row({ space: 8 }) {
              if (this.oauthProviders.google) {
                OAuthBrandIcon({ provider: 'google', iconSize: 18 })
              } else {
                AppIcon({ name: 'globe', iconSize: 17, color: C.inkFg(this.isDark), strokeWidth: 1.9 })
              }
              Text(T.fl('使用 {0} 登录', this.lang, this.oauthProviderLabel('google')))
                .fontSize(TextStyles.body2)
                .fontWeight(FontWeight.Medium)
                .fontColor(C.inkFg(this.isDark))
            }
            .justifyContent(FlexAlign.Center)
            .width('100%')
            .height(48)
            .borderRadius(C.radiusSmall)
            .backgroundColor(C.ink(this.isDark))
            .opacity(this.oauthEnabled() ? 1 : 0.6)
            .margin({ top: 6 })
            .onClick(() => {
              if (this.oauthEnabled() && this.oauthProviders.google) {
                this.startOAuthLogin('google');
              }
            })
          }
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 26, bottom: 24 })
        .borderRadius(C.radiusLarge)
        .backgroundColor(C.card(this.isDark))
        .border({ width: 0.8, color: C.line(this.isDark) })
        .alignItems(HorizontalAlign.Center)
      } else {
        Column({ space: 10 }) {
          InputShell({ icon: 'mail', isDark: this.isDark }) {
            TextInput({ placeholder: this.tr('邮箱'), text: this.regEmail })
              .placeholderColor(C.text3(this.isDark))
              .fontColor(C.text(this.isDark))
              .fontSize(TextStyles.body2)
              .backgroundColor(Color.Transparent)
              .padding(0)
              .height(44)
              .layoutWeight(1)
              .type(InputType.Email)
              .onChange((value: string) => {
                this.regEmail = value;
                this.error = '';
              })
          }

          InputShell({ icon: 'user', isDark: this.isDark }) {
            TextInput({ placeholder: this.tr('用户名（可选）'), text: this.regUsername })
              .placeholderColor(C.text3(this.isDark))
              .fontColor(C.text(this.isDark))
              .fontSize(TextStyles.body2)
              .backgroundColor(Color.Transparent)
              .padding(0)
              .height(44)
              .layoutWeight(1)
              .onChange((value: string) => {
                this.regUsername = value;
                this.error = '';
              })
          }

          if (this.regVerifyEmail) {
            Row({ space: 10 }) {
              Row({ space: 10 }) {
                AppIcon({ name: 'shield', iconSize: 17, color: C.text3(this.isDark), strokeWidth: 1.8 })
                TextInput({ placeholder: this.tr('邮箱验证码'), text: this.regCode })
                  .placeholderColor(C.text3(this.isDark))
                  .fontColor(C.text(this.isDark))
                  .fontSize(TextStyles.body2)
                  .backgroundColor(Color.Transparent)
                  .padding(0)
                  .height(44)
                  .layoutWeight(1)
                  .maxLength(8)
                  .onChange((value: string) => {
                    this.regCode = value;
                    this.error = '';
                  })
              }
              .layoutWeight(1)
              .height(44)
              .padding({ left: 14 })
              .borderRadius(C.radiusSmall)
              .backgroundColor(C.fill(this.isDark))
              .border({ width: 0.6, color: C.line(this.isDark) })

              Text(this.regCooldown > 0
                ? this.trf('重新发送 ({0}s)', this.regCooldown.toString())
                : (this.regSending ? this.tr('发送中…') : this.tr('发送验证码')))
                .fontSize(TextStyles.tiny)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.regCooldown > 0 || this.regSending ? C.text4(this.isDark) : C.text2(this.isDark))
                .textAlign(TextAlign.Center)
                .height(44)
                .padding({ left: 12, right: 12 })
                .borderRadius(C.radiusSmall)
                .backgroundColor(C.fill(this.isDark))
                .border({ width: 0.6, color: C.line(this.isDark) })
                .onClick(() => this.sendRegCode())
            }
            .width('100%')
          }

          InputShell({ icon: 'lock', isDark: this.isDark }) {
            TextInput({ placeholder: this.tr('密码（至少 8 位）'), text: this.regPassword })
              .placeholderColor(C.text3(this.isDark))
              .fontColor(C.text(this.isDark))
              .fontSize(TextStyles.body2)
              .backgroundColor(Color.Transparent)
              .padding(0)
              .height(44)
              .layoutWeight(1)
              .type(InputType.Password)
              .showPasswordIcon(false)
              .onChange((value: string) => {
                this.regPassword = value;
                this.error = '';
              })
          }

          InputShell({ icon: 'checkCircle', isDark: this.isDark }) {
            TextInput({ placeholder: this.tr('确认密码'), text: this.regConfirm })
              .placeholderColor(C.text3(this.isDark))
              .fontColor(C.text(this.isDark))
              .fontSize(TextStyles.body2)
              .backgroundColor(Color.Transparent)
              .padding(0)
              .height(44)
              .layoutWeight(1)
              .type(InputType.Password)
              .showPasswordIcon(false)
              .enterKeyType(EnterKeyType.Done)
              .onChange((value: string) => {
                this.regConfirm = value;
                this.error = '';
              })
              .onSubmit(() => {
                this.submitRegister();
              })
          }
        }
        .width('100%')

        this.messageBanner()

        this.primaryButton('注册并登录', '注册中…', this.loading, () => this.submitRegister())

        Row({ space: 6 }) {
          Text(this.tr('注册即表示同意 Osmium 服务条款与隐私政策'))
            .fontSize(TextStyles.tiny)
            .fontColor(C.text4(this.isDark))
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: 14 })
      }
    }
    .width('100%')
  }

  @Builder
  loginPage() {
    Scroll() {
      Row() {
        Column() {
          Column() {
            this.brandHeader()

            this.segmentTabs()

            if (this.authTab === 'login') {
              this.passwordLoginForm()
            } else {
              this.registerForm()
            }

            this.oauthSection()
          }
          .width('100%')
          .padding({ left: 24, right: 24, top: 24, bottom: 24 })
          .borderRadius(C.radius)
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.8, color: C.line(this.isDark) })

          Row({ space: 5 }) {
            Circle()
              .width(5)
              .height(5)
              .fill(C.green)
            Text('api.osmiumremote.org')
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
          }
          .justifyContent(FlexAlign.Center)
          .width('100%')
          .margin({ top: 18, bottom: 24 })
        }
        .width('100%')
        .constraintSize({ maxWidth: 460 })
        .padding({ left: C.pagePadding, right: C.pagePadding, top: 24, bottom: 12 })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .constraintSize({ minHeight: '100%' })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .align(Alignment.Top)
  }

  @Builder
  twoFaOverlay() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })

      Scroll() {
        Column() {
          Image($r('app.media.nexa_logo'))
            .width(62)
            .height(62)
            .objectFit(ImageFit.Contain)
            .borderRadius(12)
            .margin({ top: 30 })

          Stack() {
            AppIcon({ name: 'shield', iconSize: 21, color: C.text2(this.isDark), strokeWidth: 1.8 })
          }
          .width(46)
          .height(46)
          .borderRadius(8)
          .backgroundColor(C.fill(this.isDark))
          .margin({ top: 16 })

          Text(this.tr('两步验证'))
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.text(this.isDark))
            .margin({ top: 14 })

          Text(this.tr('请输入身份验证器中的 6 位验证码'))
            .fontSize(TextStyles.body2)
            .fontColor(C.text3(this.isDark))
            .textAlign(TextAlign.Center)
            .margin({ top: 8, bottom: 20 })

          TextInput({ placeholder: this.tr('6 位验证码'), text: this.twoFaCode })
            .placeholderColor(C.text3(this.isDark))
            .fontColor(C.text(this.isDark))
            .fontSize(22)
            .fontWeight(FontWeight.Medium)
            .letterSpacing(6)
            .textAlign(TextAlign.Center)
            .height(56)
            .type(InputType.Number)
            .maxLength(6)
            .backgroundColor(C.fill(this.isDark))
            .border({ width: 0.6, color: C.line(this.isDark) })
            .borderRadius(C.radiusSmall)
            .onChange((value: string) => {
              this.twoFaCode = value;
              this.twoFaError = '';
            })
            .onSubmit(() => {
              this.submitTwoFa();
            })

          if (this.twoFaError.length > 0) {
            Row({ space: 7 }) {
              AppIcon({ name: 'alert', iconSize: 14, color: C.red, strokeWidth: 1.9 })
              Text(this.tr(this.twoFaError))
                .fontSize(TextStyles.caption)
                .fontColor(C.text2(this.isDark))
                .lineHeight(18)
                .layoutWeight(1)
            }
            .width('100%')
            .padding({ left: 12, right: 12, top: 10, bottom: 10 })
            .borderRadius(8)
            .backgroundColor(C.fill(this.isDark))
            .border({ width: 0.6, color: C.line(this.isDark) })
            .margin({ top: 12 })
          }

          this.primaryButton('验证', '验证中…', this.twoFaBusy, () => this.submitTwoFa())

          Text(this.tr('返回登录'))
            .fontSize(TextStyles.body2)
            .fontColor(C.text2(this.isDark))
            .padding({ left: 18, right: 18, top: 10, bottom: 10 })
            .margin({ top: 14 })
            .onClick(() => this.closeTwoFa())
        }
        .width('100%')
        .constraintSize({ maxWidth: this.pageMax() })
        .padding({ left: 24, right: 24, top: 20, bottom: 28 })
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  recoveryPage() {
    Scroll() {
      Row() {
        Column() {
          Row({ space: 10 }) {
            Stack() {
              AppIcon({ name: 'arrowLeft', iconSize: 19, color: C.text(this.isDark), strokeWidth: 2 })
            }
            .width(38)
            .height(38)
            .borderRadius(9)
            .backgroundColor(C.fill(this.isDark))
            .onClick(() => this.closeRecovery())

            Text(this.tr('找回密码'))
              .fontSize(19)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.text(this.isDark))

            Blank()
          }
          .width('100%')
          .margin({ top: 4 })

          if (this.recStep === 0) {
            Text(this.tr('输入注册邮箱以查找账号'))
              .fontSize(TextStyles.body2)
              .fontColor(C.text3(this.isDark))
              .width('100%')
              .margin({ top: 22, bottom: 16 })

            InputShell({ icon: 'mail', isDark: this.isDark }) {
              TextInput({ placeholder: this.tr('邮箱'), text: this.recEmail })
                .placeholderColor(C.text3(this.isDark))
                .fontColor(C.text(this.isDark))
                .fontSize(TextStyles.body2)
                .backgroundColor(Color.Transparent)
                .padding(0)
                .height(44)
                .layoutWeight(1)
                .type(InputType.Email)
                .onChange((value: string) => {
                  this.recEmail = value;
                  this.recError = '';
                })
                .onSubmit(() => {
                  this.lookupRecovery();
                })
            }
          } else {
            Text(this.tr('选择验证方式'))
              .fontSize(TextStyles.caption)
              .fontColor(C.text3(this.isDark))
              .width('100%')
              .margin({ top: 22, bottom: 8 })

            Column({ space: 8 }) {
              ForEach(this.recChannels, (channel: RecoveryChannel, index: number) => {
                Row({ space: 12 }) {
                  Stack() {
                    if (this.recChannelIdx === index) {
                      Column()
                        .width(9)
                        .height(9)
                        .borderRadius(5)
                        .backgroundColor(C.ink(this.isDark))
                    }
                  }
                  .width(20)
                  .height(20)
                  .borderRadius(C.radiusSmall)
                  .border({
                    width: 1.5,
                    color: this.recChannelIdx === index ? C.ink(this.isDark) : C.lineStrong(this.isDark)
                  })

                  Column({ space: 2 }) {
                    Text(this.tr(this.recoveryChannelLabel(channel.channel)))
                      .fontSize(TextStyles.body2)
                      .fontWeight(this.recChannelIdx === index ? FontWeight.Medium : FontWeight.Normal)
                      .fontColor(C.text(this.isDark))
                    if (channel.masked.length > 0) {
                      Text(channel.masked)
                        .fontSize(TextStyles.tiny)
                        .fontColor(C.text3(this.isDark))
                    }
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                }
                .width('100%')
                .padding({ left: 14, right: 14, top: 11, bottom: 11 })
                .borderRadius(C.radiusSmall)
                .backgroundColor(this.recChannelIdx === index ? C.inkSoft(this.isDark) : C.fill(this.isDark))
                .onClick(() => {
                  this.recChannelIdx = index;
                })
              }, (channel: RecoveryChannel, index: number) => channel.channel + index.toString())
            }
            .width('100%')

            Text(this.tr('请输入完整邮箱以确认'))
              .fontSize(TextStyles.caption)
              .fontColor(C.text3(this.isDark))
              .width('100%')
              .margin({ top: 16, bottom: 8 })

            InputShell({ icon: 'mail', isDark: this.isDark }) {
              TextInput({ placeholder: this.tr('邮箱'), text: this.recConfirmEmail })
                .placeholderColor(C.text3(this.isDark))
                .fontColor(C.text(this.isDark))
                .fontSize(TextStyles.body2)
                .backgroundColor(Color.Transparent)
                .padding(0)
                .height(44)
                .layoutWeight(1)
                .type(InputType.Email)
                .onChange((value: string) => {
                  this.recConfirmEmail = value;
                  this.recError = '';
                })
            }

            Row({ space: 10 }) {
              Column({ space: 8 }) {
                Text(this.tr('邮箱验证码'))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.text3(this.isDark))
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Text(this.recCooldown > 0
                ? this.trf('重新发送 ({0}s)', this.recCooldown.toString())
                : (this.recSending ? this.tr('发送中…') : this.tr('发送验证码')))
                .fontSize(TextStyles.caption)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.recCooldown > 0 || this.recSending ? C.text4(this.isDark) : C.text(this.isDark))
                .onClick(() => this.sendRecoveryCode())
            }
            .width('100%')
            .margin({ top: 16, bottom: 8 })

            Column({ space: 10 }) {
              InputShell({ icon: 'shield', isDark: this.isDark }) {
                TextInput({ placeholder: this.tr('邮箱验证码'), text: this.recCode })
                  .placeholderColor(C.text3(this.isDark))
                  .fontColor(C.text(this.isDark))
                  .fontSize(TextStyles.body2)
                  .backgroundColor(Color.Transparent)
                  .padding(0)
                  .height(44)
                  .layoutWeight(1)
                  .maxLength(8)
                  .onChange((value: string) => {
                    this.recCode = value;
                    this.recError = '';
                  })
              }

              InputShell({ icon: 'lock', isDark: this.isDark }) {
                TextInput({ placeholder: this.tr('新密码（至少 8 位）'), text: this.recNewPassword })
                  .placeholderColor(C.text3(this.isDark))
                  .fontColor(C.text(this.isDark))
                  .fontSize(TextStyles.body2)
                  .backgroundColor(Color.Transparent)
                  .padding(0)
                  .height(44)
                  .layoutWeight(1)
                  .type(InputType.Password)
                  .showPasswordIcon(false)
                  .onChange((value: string) => {
                    this.recNewPassword = value;
                    this.recError = '';
                  })
              }

              InputShell({ icon: 'checkCircle', isDark: this.isDark }) {
                TextInput({ placeholder: this.tr('确认新密码'), text: this.recConfirmPassword })
                  .placeholderColor(C.text3(this.isDark))
                  .fontColor(C.text(this.isDark))
                  .fontSize(TextStyles.body2)
                  .backgroundColor(Color.Transparent)
                  .padding(0)
                  .height(44)
                  .layoutWeight(1)
                  .type(InputType.Password)
                  .showPasswordIcon(false)
                  .onChange((value: string) => {
                    this.recConfirmPassword = value;
                    this.recError = '';
                  })
              }
            }
            .width('100%')
            .margin({ top: 4 })
          }

          if (this.recError.length > 0) {
            Row({ space: 7 }) {
              AppIcon({ name: 'alert', iconSize: 14, color: C.red, strokeWidth: 1.9 })
              Text(this.tr(this.recError))
                .fontSize(TextStyles.caption)
                .fontColor(C.text2(this.isDark))
                .lineHeight(18)
                .layoutWeight(1)
            }
            .width('100%')
            .padding({ left: 12, right: 12, top: 10, bottom: 10 })
            .borderRadius(8)
            .backgroundColor(C.fill(this.isDark))
            .border({ width: 0.6, color: C.line(this.isDark) })
            .margin({ top: 12 })
          }

          if (this.recStep === 0) {
            this.primaryButton('查找账号', '查找中…', this.recBusy, () => this.lookupRecovery())
          } else {
            this.primaryButton('重置密码', '提交中…', this.recBusy, () => this.submitRecovery())

            Text(this.tr('返回上一步'))
              .fontSize(TextStyles.body2)
              .fontColor(C.text2(this.isDark))
              .padding({ left: 16, right: 16, top: 10, bottom: 10 })
              .margin({ top: 10 })
              .onClick(() => {
                this.recStep = 0;
                this.recError = '';
              })
          }
        }
        .width('100%')
        .constraintSize({ maxWidth: this.pageMax() })
        .padding({ left: C.pagePadding, right: C.pagePadding, top: 24, bottom: 28 })
      }
      .width('100%')
      .constraintSize({ minHeight: '100%' })
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .align(Alignment.Top)
  }

  private recoveryChannelLabel(channel: string): string {
    if (channel === 'recovery' || channel === 'recovery_email') {
      return '备用邮箱';
    }
    if (channel === 'email') {
      return '注册邮箱';
    }
    return channel.length > 0 ? channel : '邮箱';
  }

  @Builder
  challengePage() {
    Column() {
      Row({ space: 8 }) {
        Row() {
          AppIcon({ name: 'close', iconSize: 20, color: C.text(this.isDark), strokeWidth: 2 })
        }
        .width(40)
        .height(40)
        .justifyContent(FlexAlign.Center)
        .borderRadius(C.radiusSmall)
        .backgroundColor(C.fill(this.isDark))
        .onClick(() => this.closeChallenge())

        Column({ space: 1 }) {
          Text(this.tr('安全验证'))
            .fontSize(TextStyles.section)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.text(this.isDark))
          Text(this.tr('完成验证后将自动继续'))
            .fontSize(TextStyles.tiny)
            .fontColor(C.text3(this.isDark))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        if (this.waiting) {
          Row({ space: 4 }) {
            LoadingProgress()
              .width(14)
              .height(14)
              .color(C.text2(this.isDark))
            Text(this.tr('等待中'))
              .fontSize(TextStyles.tiny)
              .fontColor(C.text2(this.isDark))
          }
          .padding({ left: 8, right: 10, top: 4, bottom: 4 })
          .borderRadius(4)
          .backgroundColor(C.fill(this.isDark))
        }
      }
      .width('100%')
      .height(64)
      .padding({ left: 4, right: 4 })

      Stack({ alignContent: Alignment.Center }) {
        if (this.challenge !== null) {
          Web({ src: this.challenge.captchaUrl, controller: this.controller })
            .width('100%')
            .height('100%')
            .backgroundColor(Color.White)
            .javaScriptAccess(true)
            .domStorageAccess(true)
            .fileAccess(false)
            .onLoadIntercept((event) => {
              return event !== undefined && event.data.isMainFrame() &&
                this.onResultNavigation(event.data.getRequestUrl());
            })
            .onPageBegin((event) => {
              if (event !== undefined && this.onResultNavigation(event.url)) return;
              this.captchaLoading = true;
            })
            .onPageEnd(() => {
              this.captchaLoading = false;
            })
        }
        if (this.captchaLoading) {
          Column({ space: 10 }) {
            LoadingProgress()
              .width(26)
              .height(26)
              .color(C.text2(this.isDark))
            Text(this.tr('正在加载验证'))
              .fontSize(TextStyles.body2)
              .fontColor(C.text2(this.isDark))
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor(C.bg(this.isDark))
        }
      }
      .width('100%')
      .layoutWeight(1)
      .borderRadius(C.radius)
      .clip(true)
      .backgroundColor(Color.White)

      if (this.challengeError.length > 0) {
        Row({ space: 6 }) {
          AppIcon({ name: 'alert', iconSize: 14, color: C.red, strokeWidth: 1.9 })
          Text(this.challengeError)
            .fontSize(TextStyles.caption)
            .fontColor(C.text2(this.isDark))
            .layoutWeight(1)
        }
        .width('100%')
        .padding({ top: 10, bottom: 2 })
      }

      Row({ space: 10 }) {
        Text(this.tr('在浏览器中打开'))
          .fontSize(TextStyles.body2)
          .fontColor(C.text(this.isDark))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .height(44)
          .borderRadius(8)
          .backgroundColor(C.fill(this.isDark))
          .border({ width: 0.6, color: C.line(this.isDark) })
          .onClick(() => this.openInBrowser())

        Text(this.tr('取消'))
          .fontSize(TextStyles.body2)
          .fontColor(C.text2(this.isDark))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .height(44)
          .borderRadius(8)
          .backgroundColor(C.fill(this.isDark))
          .onClick(() => this.closeChallenge())
      }
      .width('100%')
      .margin({ top: 12, bottom: 8 })
    }
    .width('100%')
    .height('100%')
    .padding({ left: C.pagePadding, right: C.pagePadding, top: 36 })
    .backgroundColor(C.bg(this.isDark))
  }

  build() {
    Stack() {
      if (this.recOpen) {
        this.recoveryPage()
      } else {
        this.loginPage()
      }

      if (this.twoFaToken.length > 0) {
        this.twoFaOverlay()
      }

      if (this.oauthDialogVisible) {
        this.oauthDialog()
      }

      if (this.challenge !== null) {
        this.challengePage()
      }
    }
    .width('100%')
    .height('100%')
    .linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })
    .onAreaChange((oldArea: Area, newArea: Area) => {
      this.pageWidth = Number(newArea.width);
    })
  }
}
