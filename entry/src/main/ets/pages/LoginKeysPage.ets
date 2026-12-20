import { common, Want } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { pasteboard } from '@kit.BasicServicesKit';
import { webview } from '@kit.ArkWeb';
import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';
import { NavHeader, SectionHeader, EmptyState, GradientButton } from '../components/Basics';
import {
  AccountSession,
  ChallengeInfo,
  ChallengeOutcome,
  CodeOutcome,
  LoginKeyCreateOutcome,
  LoginKeyItem,
  LoginKeyListOutcome
} from '../models/Models';
import { Store } from '../services/Store';
import { ActionResult, OsmiumApi } from '../services/OsmiumApi';

const KEY_POLL_INTERVAL: number = 5000;
const KEY_LONG_POLL_THRESHOLD: number = 11000;

/**
 * Login-key management (登录密钥): list, create and revoke the passwordless
 * keys issued by the real Osmium account API. The flow mirrors the Android
 * client: e-mail confirmation code (with captcha challenge support) then the
 * new key is revealed exactly once.
 */
@Entry
@Component
struct LoginKeysPage {
  @StorageLink('isDark') isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';
  @State pageWidth: number = 360;
  @State session: AccountSession | null = null;
  @State keys: LoginKeyItem[] = [];
  @State maxKeys: number = 10;
  @State loading: boolean = true;
  @State error: string = '';
  @State deletingId: string = '';

  // Create flow.
  @State showCreate: boolean = false;
  @State confirmEmail: string = '';
  @State maskedEmail: string = '';
  @State keyName: string = '';
  @State code: string = '';
  @State sending: boolean = false;
  @State creating: boolean = false;
  @State cooldown: number = 0;
  @State createError: string = '';
  @State codeSent: boolean = false;

  // Created key reveal.
  @State createdVisible: boolean = false;
  @State createdKey: string = '';
  @State createdCopied: boolean = false;

  // Captcha challenge.
  @State challenge: ChallengeInfo | null = null;
  @State challengeError: string = '';
  @State captchaLoading: boolean = true;
  @State waiting: boolean = false;
  @State challengeEmail: string = '';

  private controller: webview.WebviewController = new webview.WebviewController();
  private pollTimer: number = -1;
  private pollingChallenge: ChallengeInfo | null = null;
  private resultNotificationReceived: boolean = false;
  private cooldownTimer: number = -1;

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  private trf(key: string, a: string, b: string = '', c: string = ''): string {
    return T.fl(key, this.lang, a, b, c);
  }

  aboutToAppear(): void {
    this.session = Store.loadSession();
    if (this.session !== null) {
      if (this.session.email.length > 0) {
        this.confirmEmail = this.session.email;
      }
      this.loadKeys();
    } else {
      this.loading = false;
    }
  }

  aboutToDisappear(): void {
    this.stopPolling();
    this.challenge = null;
    if (this.cooldownTimer >= 0) {
      clearInterval(this.cooldownTimer);
      this.cooldownTimer = -1;
    }
  }

  private async loadKeys(): Promise<void> {
    const session = this.session;
    if (session === null) {
      return;
    }
    this.loading = true;
    this.error = '';
    try {
      const outcome: LoginKeyListOutcome = await OsmiumApi.fetchLoginKeys(session);
      if (outcome.ok) {
        this.keys = outcome.keys;
        this.maxKeys = outcome.maxKeys;
      } else {
        this.error = outcome.message.length > 0 ? outcome.message : this.tr('无法获取登录密钥');
      }
    } finally {
      this.loading = false;
    }
  }

  private validEmail(value: string): boolean {
    const email = value.trim();
    return email.indexOf('@') > 0 && email.indexOf('.') > email.indexOf('@') + 1;
  }

  private openCreate(): void {
    const session = this.session;
    if (session === null) {
      return;
    }
    if (this.keys.length >= this.maxKeys) {
      promptAction.showToast({ message: this.tr('登录密钥数量已达上限') });
      return;
    }
    if (session.email.length === 0) {
      promptAction.showToast({ message: this.tr('请先绑定邮箱') });
      return;
    }
    this.confirmEmail = '';
    this.maskedEmail = session.email;
    this.keyName = '';
    this.code = '';
    this.createError = '';
    this.codeSent = false;
    this.cooldown = 0;
    this.showCreate = true;
  }

  private closeCreate(): void {
    if (this.creating) {
      return;
    }
    this.showCreate = false;
    this.createError = '';
  }

  private startCooldown(): void {
    this.cooldown = 60;
    if (this.cooldownTimer >= 0) {
      clearInterval(this.cooldownTimer);
    }
    this.cooldownTimer = setInterval(() => {
      if (this.cooldown > 0) {
        this.cooldown = this.cooldown - 1;
      }
      if (this.cooldown <= 0 && this.cooldownTimer >= 0) {
        clearInterval(this.cooldownTimer);
        this.cooldownTimer = -1;
      }
    }, 1000);
  }

  private async sendCode(): Promise<void> {
    if (this.sending || this.cooldown > 0) {
      return;
    }
    const session = this.session;
    if (session === null) {
      return;
    }
    const confirm = this.confirmEmail.trim().toLowerCase();
    if (!this.validEmail(confirm)) {
      this.createError = this.tr('请输入完整邮箱以确认');
      return;
    }
    this.createError = '';
    this.sending = true;
    try {
      const outcome: CodeOutcome = await OsmiumApi.sendLoginKeyCode(session, confirm);
      if (outcome.challenge !== null) {
        this.openChallenge(outcome.challenge, confirm);
        return;
      }
      if (outcome.ok) {
        this.startCooldown();
        this.codeSent = true;
        this.createError = '';
        promptAction.showToast({ message: this.tr('验证码已发送至邮箱') });
      } else {
        this.createError = outcome.message.length > 0 ? outcome.message : this.tr('验证码发送失败，请稍后重试');
      }
    } finally {
      this.sending = false;
    }
  }

  private async submitCreate(): Promise<void> {
    if (this.creating) {
      return;
    }
    const session = this.session;
    if (session === null) {
      return;
    }
    const digits = this.code.trim();
    if (digits.length !== 6) {
      this.createError = this.tr('请输入 6 位邮箱验证码');
      return;
    }
    const name = this.keyName.trim().length > 0 ? this.keyName.trim() : this.tr('登录密钥');
    this.createError = '';
    this.creating = true;
    try {
      const outcome: LoginKeyCreateOutcome = await OsmiumApi.createLoginKey(session, digits, name);
      if (outcome.ok && outcome.loginKey.length > 0) {
        this.showCreate = false;
        this.createdKey = outcome.loginKey;
        this.createdCopied = false;
        this.createdVisible = true;
        this.loadKeys();
      } else {
        this.createError = outcome.message.length > 0 ? outcome.message : this.tr('无法创建登录密钥');
      }
    } finally {
      this.creating = false;
    }
  }

  private copyCreated(): void {
    try {
      const data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.createdKey);
      pasteboard.getSystemPasteboard().setData(data).then(() => {
        this.createdCopied = true;
        promptAction.showToast({ message: this.tr('登录密钥已复制'), duration: 1600 });
      }).catch(() => {
        promptAction.showToast({ message: this.tr('无法写入剪贴板'), duration: 1600 });
      });
    } catch (e) {
      promptAction.showToast({ message: this.tr('无法写入剪贴板'), duration: 1600 });
    }
  }

  private confirmDelete(item: LoginKeyItem): void {
    AlertDialog.show({
      title: this.tr('删除登录密钥'),
      message: this.tr('删除后使用该密钥的设备将无法继续登录，确定删除吗？'),
      autoCancel: true,
      primaryButton: {
        value: this.tr('取消'),
        action: () => {
        }
      },
      secondaryButton: {
        value: this.tr('删除'),
        fontColor: C.red,
        action: () => {
          this.removeKey(item.id);
        }
      }
    });
  }

  private async removeKey(id: string): Promise<void> {
    const session = this.session;
    if (session === null || this.deletingId.length > 0) {
      return;
    }
    this.deletingId = id;
    this.error = '';
    try {
      const result: ActionResult = await OsmiumApi.deleteLoginKey(session, id);
      if (result.ok) {
        const next: LoginKeyItem[] = [];
        for (let i = 0; i < this.keys.length; i++) {
          if (this.keys[i].id !== id) {
            next.push(this.keys[i]);
          }
        }
        this.keys = next;
        promptAction.showToast({ message: this.tr('登录密钥已删除') });
      } else {
        this.error = result.message.length > 0 ? result.message : this.tr('无法删除登录密钥');
      }
    } finally {
      this.deletingId = '';
    }
  }

  // ---- Captcha challenge -------------------------------------------------

  private openChallenge(challenge: ChallengeInfo, email: string): void {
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
      // A login-key send-code challenge does not issue a new session; if one
      // arrives anyway, keep the existing account session untouched.
      this.completeChallenge();
      return;
    }
    if (outcome.pending) {
      this.challengeError = '';
      this.schedulePoll(
        (!notifiedBeforeRequest && this.resultNotificationReceived) ||
        Date.now() - started >= KEY_LONG_POLL_THRESHOLD ? 0 : KEY_POLL_INTERVAL);
      return;
    }
    if (outcome.networkError) {
      this.challengeError = this.tr(outcome.message) + this.tr('，正在重试');
      this.schedulePoll(KEY_POLL_INTERVAL);
      return;
    }
    if (outcome.verified) {
      this.completeChallenge();
      return;
    }
    this.closeChallenge();
    this.createError = outcome.message.length > 0 ? outcome.message : this.tr('安全验证失败，请重试');
  }

  private completeChallenge(): void {
    this.closeChallenge();
    this.startCooldown();
    this.codeSent = true;
    this.createError = '';
    promptAction.showToast({ message: this.tr('验证码已发送至邮箱') });
  }

  private closeChallenge(): void {
    this.stopPolling();
    this.challenge = null;
    this.challengeError = '';
    this.pollingChallenge = null;
    try {
      this.controller.stop();
    } catch (e) {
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

  // ---- Formatting --------------------------------------------------------

  private pad2(value: number): string {
    return value < 10 ? '0' + value.toString() : value.toString();
  }

  private formatTime(raw: number): string {
    if (raw <= 0) {
      return '';
    }
    const ms = raw > 100000000000 ? raw : raw * 1000;
    const date = new Date(ms);
    return date.getFullYear().toString() + '-' + this.pad2(date.getMonth() + 1) + '-' + this.pad2(date.getDate());
  }

  private keyMeta(item: LoginKeyItem): string {
    let meta = item.prefix;
    if (item.createdAt > 0) {
      if (meta.length > 0) {
        meta += ' · ';
      }
      meta += this.trf('创建于 {0}', this.formatTime(item.createdAt));
    }
    if (item.lastUsedAt > 0) {
      meta += this.trf(' · 最近使用 {0}', this.formatTime(item.lastUsedAt));
    }
    return meta;
  }

  private formMax(): number {
    return Layout.formMax(this.pageWidth);
  }

  // ---- UI ----------------------------------------------------------------

  @Builder
  heroCard() {
    Row({ space: 14 }) {
      Stack() {
        AppIcon({ name: 'key', iconSize: 22, color: C.text2(this.isDark), strokeWidth: 1.8 })
      }
      .width(46)
      .height(46)
      .borderRadius(8)
      .backgroundColor(C.fill(this.isDark))

      Column({ space: 3 }) {
        Text(this.tr('登录密钥'))
          .fontSize(TextStyles.body)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text(this.isDark))
        Text(this.tr('使用登录密钥可在新设备上免密登录账号，密钥仅在创建时完整显示一次'))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
          .lineHeight(19)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(14)
    .borderRadius(C.radius)
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.6, color: C.line(this.isDark) })
  }

  @Builder
  keyRow(item: LoginKeyItem, index: number, last: boolean) {
    Column() {
      Row({ space: 12 }) {
        Stack() {
          AppIcon({ name: 'key', iconSize: 18, color: C.text2(this.isDark), strokeWidth: 1.8 })
        }
        .width(38)
        .height(38)
        .borderRadius(8)
        .backgroundColor(C.fill(this.isDark))

        Column({ space: 3 }) {
          Text(item.name.length > 0 ? item.name : this.tr('登录密钥'))
            .fontSize(TextStyles.body2)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.text(this.isDark))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.keyMeta(item))
            .fontSize(TextStyles.tiny)
            .fontColor(C.text3(this.isDark))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.deletingId === item.id ? this.tr('删除中…') : this.tr('删除'))
          .fontSize(TextStyles.caption)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.deletingId.length > 0 ? C.text4(this.isDark) : C.red)
          .padding({ left: 10, right: 10, top: 7, bottom: 7 })
          .borderRadius(6)
          .border({ width: 0.6, color: C.line(this.isDark) })
          .onClick(() => {
            if (this.deletingId.length === 0) {
              this.confirmDelete(item);
            }
          })
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 13, bottom: 13 })

      if (!last) {
        Divider()
          .strokeWidth(0.5)
          .color(C.line(this.isDark))
          .margin({ left: 68, right: 14 })
      }
    }
    .width('100%')
  }

  @Builder
  listSection() {
    Column() {
      Stack({ alignContent: Alignment.End }) {
        SectionHeader({ title: '已创建的密钥', isDark: this.isDark })
        Text(this.keys.length.toString() + ' / ' + this.maxKeys.toString())
          .fontSize(TextStyles.tiny)
          .fontColor(C.text3(this.isDark))
          .margin({ bottom: 10 })
      }
      .width('100%')

      if (this.error.length > 0) {
        Row({ space: 7 }) {
          AppIcon({ name: 'alert', iconSize: 14, color: C.red, strokeWidth: 2 })
          Text(this.tr(this.error))
            .fontSize(TextStyles.caption)
            .fontColor(C.red)
            .layoutWeight(1)
          Text(this.tr('重试'))
            .fontSize(TextStyles.caption)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.text(this.isDark))
            .onClick(() => this.loadKeys())
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .borderRadius(8)
        .backgroundColor(C.fill(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })
        .margin({ bottom: 10 })
      }

      if (this.loading) {
        Row({ space: 8 }) {
          LoadingProgress()
            .width(18)
            .height(18)
            .color(C.text2(this.isDark))
          Text(this.tr('正在加载'))
            .fontSize(TextStyles.body2)
            .fontColor(C.text3(this.isDark))
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 28, bottom: 28 })
        .borderRadius(C.radius)
        .backgroundColor(C.card(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })
      } else if (this.keys.length === 0) {
        Column({ space: 8 }) {
          Stack() {
            AppIcon({ name: 'key', iconSize: 22, color: C.text3(this.isDark), strokeWidth: 1.8 })
          }
          .width(50)
          .height(50)
          .borderRadius(10)
          .backgroundColor(C.fill(this.isDark))
          Text(this.tr('还没有登录密钥'))
            .fontSize(TextStyles.body2)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.text(this.isDark))
          Text(this.tr('创建一个登录密钥，即可在其他设备上免密登录'))
            .fontSize(TextStyles.caption)
            .fontColor(C.text3(this.isDark))
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .padding({ top: 26, bottom: 26, left: 18, right: 18 })
        .borderRadius(C.radius)
        .backgroundColor(C.card(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })
      } else {
        Column() {
          ForEach(this.keys, (item: LoginKeyItem, index: number) => {
            this.keyRow(item, index, index === this.keys.length - 1)
          }, (item: LoginKeyItem) => item.id + item.prefix)
        }
        .width('100%')
        .borderRadius(C.radius)
        .backgroundColor(C.card(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })
        .clip(true)
      }

      Row() {
        GradientButton({
          label: this.keys.length >= this.maxKeys ? '登录密钥数量已达上限' : '新建登录密钥',
          icon: 'plus',
          isDark: this.isDark,
          isEnabled: !this.loading && this.keys.length < this.maxKeys && this.session !== null,
          onTap: () => this.openCreate()
        })
      }
      .width('100%')
      .margin({ top: 16 })
    }
    .width('100%')
    .margin({ top: 20 })
  }

  @Builder
  codeField() {
    Row({ space: 10 }) {
      Row({ space: 10 }) {
        AppIcon({ name: 'shield', iconSize: 17, color: C.text3(this.isDark), strokeWidth: 1.8 })
        TextInput({ placeholder: this.tr('邮箱验证码'), text: this.code })
          .placeholderColor(C.text3(this.isDark))
          .fontColor(C.text(this.isDark))
          .fontSize(TextStyles.body2)
          .backgroundColor(Color.Transparent)
          .padding(0)
          .height(50)
          .layoutWeight(1)
          .maxLength(6)
          .type(InputType.Number)
          .onChange((value: string) => {
            this.code = value;
            this.createError = '';
          })
      }
      .layoutWeight(1)
      .height(52)
      .padding({ left: 14, right: 10 })
      .borderRadius(10)
      .backgroundColor(C.fill(this.isDark))
      .border({ width: 0.6, color: C.line(this.isDark) })

      Text(this.cooldown > 0
        ? this.trf('重新发送 ({0}s)', this.cooldown.toString())
        : (this.sending ? this.tr('发送中…') : this.tr('发送验证码')))
        .fontSize(TextStyles.tiny)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.cooldown > 0 || this.sending ? C.text4(this.isDark) : C.text2(this.isDark))
        .textAlign(TextAlign.Center)
        .height(52)
        .padding({ left: 12, right: 12 })
        .borderRadius(10)
        .backgroundColor(C.fill(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })
        .onClick(() => this.sendCode())
    }
    .width('100%')
  }

  @Builder
  createOverlay() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#99000000')
        .onClick(() => this.closeCreate())

      Scroll() {
        Row() {
          Column({ space: 12 }) {
            Row() {
              Text(this.tr('新建登录密钥'))
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.text(this.isDark))
                .layoutWeight(1)
              Stack() {
                AppIcon({ name: 'close', iconSize: 18, color: C.text2(this.isDark), strokeWidth: 2 })
              }
              .width(36)
              .height(36)
              .borderRadius(8)
              .backgroundColor(C.fill(this.isDark))
              .onClick(() => this.closeCreate())
            }
            .width('100%')

            Text(this.tr('验证邮箱并设置名称后，系统会生成一条仅显示一次的登录密钥'))
              .fontSize(TextStyles.caption)
              .fontColor(C.text3(this.isDark))
              .lineHeight(19)
              .width('100%')

            if (this.maskedEmail.length > 0) {
              Text(this.trf('接收邮箱：{0}', this.maskedEmail))
                .fontSize(TextStyles.caption)
                .fontColor(C.text3(this.isDark))
                .width('100%')
            }

            Column({ space: 6 }) {
              Text(this.tr('确认邮箱'))
                .fontSize(TextStyles.tiny)
                .fontColor(C.text3(this.isDark))
                .width('100%')
              Row({ space: 10 }) {
                AppIcon({ name: 'mail', iconSize: 17, color: C.text3(this.isDark), strokeWidth: 1.8 })
                TextInput({ placeholder: this.tr('请输入完整邮箱'), text: this.confirmEmail })
                  .placeholderColor(C.text3(this.isDark))
                  .fontColor(C.text(this.isDark))
                  .fontSize(TextStyles.body2)
                  .backgroundColor(Color.Transparent)
                  .padding(0)
                  .height(50)
                  .layoutWeight(1)
                  .type(InputType.Email)
                  .onChange((value: string) => {
                    this.confirmEmail = value;
                    this.createError = '';
                  })
              }
              .width('100%')
              .height(52)
              .padding({ left: 14, right: 12 })
              .borderRadius(10)
              .backgroundColor(C.fill(this.isDark))
              .border({ width: 0.6, color: C.line(this.isDark) })
            }
            .width('100%')

            Column({ space: 6 }) {
              Text(this.tr('密钥名称（可选）'))
                .fontSize(TextStyles.tiny)
                .fontColor(C.text3(this.isDark))
                .width('100%')
              Row({ space: 10 }) {
                AppIcon({ name: 'edit', iconSize: 17, color: C.text3(this.isDark), strokeWidth: 1.8 })
                TextInput({ placeholder: this.tr('例如：我的笔记本'), text: this.keyName })
                  .placeholderColor(C.text3(this.isDark))
                  .fontColor(C.text(this.isDark))
                  .fontSize(TextStyles.body2)
                  .backgroundColor(Color.Transparent)
                  .padding(0)
                  .height(50)
                  .layoutWeight(1)
                  .maxLength(32)
                  .onChange((value: string) => {
                    this.keyName = value;
                  })
              }
              .width('100%')
              .height(52)
              .padding({ left: 14, right: 12 })
              .borderRadius(10)
              .backgroundColor(C.fill(this.isDark))
              .border({ width: 0.6, color: C.line(this.isDark) })
            }
            .width('100%')

            this.codeField()

            if (this.codeSent) {
              Row({ space: 6 }) {
                AppIcon({ name: 'checkCircle', iconSize: 14, color: C.green, strokeWidth: 2 })
                Text(this.tr('验证码已发送至邮箱'))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.green)
              }
              .width('100%')
            }

            if (this.createError.length > 0) {
              Row({ space: 7 }) {
                AppIcon({ name: 'alert', iconSize: 14, color: C.red, strokeWidth: 2 })
                Text(this.tr(this.createError))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.red)
                  .lineHeight(18)
                  .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 10, bottom: 10 })
              .borderRadius(8)
              .backgroundColor(C.fill(this.isDark))
            }

            Row({ space: 10 }) {
              Text(this.tr('取消'))
                .fontSize(TextStyles.body2)
                .fontColor(C.text2(this.isDark))
                .textAlign(TextAlign.Center)
                .layoutWeight(1)
                .height(48)
                .borderRadius(8)
                .backgroundColor(C.fill(this.isDark))
                .onClick(() => this.closeCreate())

              Row({ space: 7 }) {
                if (this.creating) {
                  LoadingProgress()
                    .width(18)
                    .height(18)
                    .color(C.inkFg(this.isDark))
                }
                Text(this.creating ? this.tr('创建中…') : this.tr('创建密钥'))
                  .fontSize(TextStyles.body2)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C.inkFg(this.isDark))
              }
              .justifyContent(FlexAlign.Center)
              .layoutWeight(1)
              .height(48)
              .borderRadius(8)
              .backgroundColor(C.ink(this.isDark))
              .opacity(this.creating ? 0.75 : 1)
              .onClick(() => this.submitCreate())
            }
            .width('100%')
            .margin({ top: 4 })
          }
          .width('100%')
          .constraintSize({ maxWidth: 440 })
          .padding(20)
          .borderRadius(C.radiusLarge)
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.6, color: C.lineStrong(this.isDark) })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding(20)
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.Center)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  createdOverlay() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#99000000')

      Column({ space: 14 }) {
        Stack() {
          AppIcon({ name: 'checkCircle', iconSize: 24, color: C.text2(this.isDark), strokeWidth: 1.8 })
        }
        .width(52)
        .height(52)
        .borderRadius(10)
        .backgroundColor(C.fill(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })

        Text(this.tr('登录密钥已创建'))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.text(this.isDark))

        Text(this.tr('密钥仅会完整显示这一次，请立即复制并妥善保存'))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
          .textAlign(TextAlign.Center)
          .lineHeight(19)

        Text(this.createdKey)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text(this.isDark))
          .copyOption(CopyOptions.LocalDevice)
          .width('100%')
          .padding(14)
          .borderRadius(8)
          .backgroundColor(C.fill(this.isDark))
          .border({ width: 0.6, color: C.line(this.isDark) })
          .textAlign(TextAlign.Center)

        Row({ space: 10 }) {
          Text(this.createdCopied ? this.tr('已复制') : this.tr('复制密钥'))
            .fontSize(TextStyles.body2)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.inkFg(this.isDark))
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(48)
            .borderRadius(8)
            .backgroundColor(C.ink(this.isDark))
            .onClick(() => this.copyCreated())

          Text(this.tr('我已保存'))
            .fontSize(TextStyles.body2)
            .fontColor(C.text2(this.isDark))
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
            .height(48)
            .borderRadius(8)
            .backgroundColor(C.fill(this.isDark))
            .onClick(() => {
              this.createdVisible = false;
              this.createdKey = '';
              this.code = '';
            })
        }
        .width('100%')
        .margin({ top: 4 })
      }
      .width('100%')
      .constraintSize({ maxWidth: 400 })
      .padding(22)
      .borderRadius(C.radiusLarge)
      .backgroundColor(C.card(this.isDark))
      .border({ width: 0.6, color: C.lineStrong(this.isDark) })
      .alignItems(HorizontalAlign.Center)
      .margin({ left: 20, right: 20 })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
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
        .borderRadius(10)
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
          .justifyContent(FlexAlign.Center).linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })
        }
      }
      .width('100%')
      .layoutWeight(1)
      .borderRadius(C.radius)
      .clip(true)
      .backgroundColor(Color.White)

      if (this.challengeError.length > 0) {
        Row({ space: 6 }) {
          AppIcon({ name: 'alert', iconSize: 14, color: C.red, strokeWidth: 2 })
          Text(this.challengeError)
            .fontSize(TextStyles.caption)
            .fontColor(C.red)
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
    .padding({ left: C.pagePadding, right: C.pagePadding, top: 36 }).linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })
  }

  build() {
    Stack() {
      Column() {
        Row() {
          NavHeader({
            title: '登录密钥',
            isDark: this.isDark,
            onBack: () => router.back()
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: Layout.topInset(this.pageWidth) })

        Scroll() {
          Row() {
            Column() {
              if (this.session === null) {
                Column() {
                  EmptyState({
                    icon: 'key',
                    title: '请先登录 NexaOsmium 账号',
                    subtitle: '登录后可以创建和管理免密登录密钥',
                    isDark: this.isDark
                  })
                }
                .width('100%')
                .margin({ top: 28 })
              } else {
                this.heroCard()
                this.listSection()
              }
            }
            .width('100%')
            .constraintSize({ maxWidth: this.formMax() })
            .padding({ left: C.pagePadding, right: C.pagePadding, top: 12, bottom: 40 })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')

      if (this.showCreate) {
        this.createOverlay()
      }

      if (this.createdVisible) {
        this.createdOverlay()
      }

      if (this.challenge !== null) {
        this.challengePage()
      }
    }
    .width('100%')
    .height('100%').linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })
    .onAreaChange((oldArea: Area, newArea: Area) => {
      this.pageWidth = Number(newArea.width);
    })
  }
}
