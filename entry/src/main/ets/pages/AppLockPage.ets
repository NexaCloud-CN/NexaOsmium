import { promptAction, router } from '@kit.ArkUI';
import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';
import { NavHeader, ValueRow } from '../components/Basics';
import { PinPad } from '../components/PinPad';
import { AppLock, LockCheck } from '../services/AppLock';

/**
 * Settings page for the local application lock. Setting, changing and turning
 * off the password all share the numeric keypad used at launch, so the flow
 * reads as one continuous HarmonyOS surface. The verification steps honour the
 * same cooldown and attempt limits as the launch lock.
 */
@Entry
@Component
struct AppLockPage {
  @StorageLink('isDark') isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';
  @State pageWidth: number = 360;
  @State lockOn: boolean = false;
  @State mode: string = 'intro';
  @State pin: string = '';
  @State firstPin: string = '';
  @State error: string = '';
  @State busy: boolean = false;
  @State lockSeconds: number = 0;
  @State remaining: number = AppLock.MAX_ATTEMPTS;

  private ticker: number = -1;

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  private trf(key: string, a: string): string {
    return T.fl(key, this.lang, a);
  }

  aboutToAppear(): void {
    this.lockOn = AppLock.isEnabled();
    this.refreshState();
  }

  aboutToDisappear(): void {
    this.stopTicker();
  }

  private refreshState(): void {
    const state = AppLock.status();
    this.remaining = state.remainingAttempts;
    this.lockSeconds = state.lockedSeconds;
    if (state.locked) {
      this.error = this.trf('尝试次数过多，请 {0} 秒后再试', this.lockSeconds.toString());
      this.startTicker();
    }
  }

  private startTicker(): void {
    if (this.ticker >= 0) {
      return;
    }
    this.ticker = setInterval(() => {
      if (this.lockSeconds > 0) {
        this.lockSeconds = this.lockSeconds - 1;
        if (this.lockSeconds === 0) {
          this.error = '';
          this.remaining = AppLock.status().remainingAttempts;
          this.stopTicker();
        } else {
          this.error = this.trf('尝试次数过多，请 {0} 秒后再试', this.lockSeconds.toString());
        }
      }
    }, 1000);
  }

  private stopTicker(): void {
    if (this.ticker >= 0) {
      clearInterval(this.ticker);
      this.ticker = -1;
    }
  }

  private start(mode: string): void {
    this.mode = mode;
    this.pin = '';
    this.firstPin = '';
    this.error = '';
    this.busy = false;
    this.refreshState();
  }

  private goBack(): void {
    if (this.mode !== 'intro') {
      this.start('intro');
      return;
    }
    router.back();
  }

  private addDigit(digit: string): void {
    if (this.busy || this.lockSeconds > 0 || this.pin.length >= AppLock.PIN_LENGTH) {
      return;
    }
    this.pin = this.pin + digit;
    this.error = '';
    if (this.pin.length === AppLock.PIN_LENGTH) {
      this.complete();
    }
  }

  private removeDigit(): void {
    if (this.busy) {
      return;
    }
    this.pin = this.pin.slice(0, Math.max(0, this.pin.length - 1));
  }

  private applyFailure(result: LockCheck): void {
    this.pin = '';
    if (result.lockedSeconds > 0) {
      this.lockSeconds = result.lockedSeconds;
      this.error = this.trf('尝试次数过多，请 {0} 秒后再试', this.lockSeconds.toString());
      this.startTicker();
    } else {
      this.remaining = result.remainingAttempts;
      this.error = this.trf('密码错误，还可尝试 {0} 次', this.remaining.toString());
    }
  }

  private async complete(): Promise<void> {
    this.busy = true;
    const pin = this.pin;
    try {
      if (this.mode === 'setupNew') {
        this.firstPin = pin;
        this.pin = '';
        this.mode = 'setupConfirm';
      } else if (this.mode === 'setupConfirm') {
        if (pin === this.firstPin) {
          await AppLock.setPin(pin);
          this.lockOn = true;
          this.start('intro');
          promptAction.showToast({ message: this.tr('应用锁已开启') });
        } else {
          this.firstPin = '';
          this.pin = '';
          this.mode = 'setupNew';
          this.error = this.tr('两次输入不一致，请重新设置');
        }
      } else if (this.mode === 'verifyChange') {
        const result = await AppLock.verify(pin);
        if (result.ok) {
          this.firstPin = '';
          this.pin = '';
          this.mode = 'setupNew';
          this.error = '';
          this.remaining = AppLock.MAX_ATTEMPTS;
        } else {
          this.applyFailure(result);
        }
      } else if (this.mode === 'verifyOff') {
        const result = await AppLock.verify(pin);
        if (result.ok) {
          AppLock.disable();
          this.lockOn = false;
          this.start('intro');
          promptAction.showToast({ message: this.tr('应用锁已关闭') });
        } else {
          this.applyFailure(result);
        }
      }
    } catch (e) {
      this.firstPin = '';
      this.pin = '';
      this.mode = 'setupNew';
      this.error = this.tr('操作失败，请稍后重试');
    } finally {
      this.busy = false;
    }
  }

  private flowTitle(): string {
    if (this.mode === 'setupNew') {
      return this.tr('设置密码');
    }
    if (this.mode === 'setupConfirm') {
      return this.tr('确认密码');
    }
    if (this.mode === 'verifyChange') {
      return this.tr('验证当前密码');
    }
    return this.tr('关闭应用锁');
  }

  private flowHint(): string {
    if (this.mode === 'setupNew') {
      return this.tr('输入 4 位数字密码');
    }
    if (this.mode === 'setupConfirm') {
      return this.tr('再次输入以确认');
    }
    if (this.mode === 'verifyChange') {
      return this.tr('输入当前密码以继续');
    }
    return this.tr('输入当前密码以确认关闭');
  }

  private flowIcon(): string {
    if (this.mode === 'setupNew' || this.mode === 'setupConfirm') {
      return 'key';
    }
    return 'shield';
  }

  @Builder
  pinDots() {
    Row({ space: 18 }) {
      ForEach([0, 1, 2, 3], (index: number) => {
        Stack()
          .width(15)
          .height(15)
          .borderRadius(8)
          .backgroundColor(index < this.pin.length ? C.ink(this.isDark) : Color.Transparent)
          .border({
            width: index < this.pin.length ? 0 : 1.6,
            color: index < this.pin.length ? C.ink(this.isDark) : C.text4(this.isDark)
          })
      }, (index: number) => index.toString())
    }
    .justifyContent(FlexAlign.Center)
    .margin({ top: 28 })
  }

  @Builder
  featureRow(icon: string, text: string) {
    Row({ space: 10 }) {
      Stack() {
        AppIcon({ name: icon, iconSize: 15, color: C.text2(this.isDark), strokeWidth: 1.8 })
      }
      .width(30)
      .height(30)
      .borderRadius(6)
      .backgroundColor(C.fill(this.isDark))

      Text(this.tr(text))
        .fontSize(TextStyles.caption)
        .fontColor(C.text2(this.isDark))
        .lineHeight(18)
        .layoutWeight(1)
    }
    .width('100%')
  }

  @Builder
  heroCard() {
    Column({ space: 10 }) {
        Stack() {
          AppIcon({
            name: this.lockOn ? 'lock' : 'unlock',
            iconSize: 28,
            color: this.lockOn ? C.text(this.isDark) : C.text3(this.isDark),
            strokeWidth: 1.7
          })
        }
        .width(60)
        .height(60)
        .borderRadius(12)
        .backgroundColor(this.lockOn ? C.fill(this.isDark) : C.cardSoft(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })

        Text(this.tr('应用锁'))
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(C.text(this.isDark))

        Row({ space: 6 }) {
          Circle()
            .width(6)
            .height(6)
            .fill(this.lockOn ? C.green : C.text4(this.isDark))
          Text(this.lockOn ? this.tr('已开启') : this.tr('已关闭'))
            .fontSize(TextStyles.caption)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.lockOn ? C.green : C.text3(this.isDark))
        }
        .padding({ left: 9, right: 9, top: 4, bottom: 4 })
        .borderRadius(4)
        .backgroundColor(C.fill(this.isDark))

        Text(this.tr(this.lockOn ? '已开启：启动 NexaOsmium 时需要输入密码' : '未开启：启动时直接进入'))
          .fontSize(TextStyles.body2)
          .fontColor(C.text3(this.isDark))
          .textAlign(TextAlign.Center)
          .lineHeight(21)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .padding({ left: 24, right: 24, top: 28, bottom: 26 })
    .width('100%')
    .borderRadius(C.radius)
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.5, color: C.line(this.isDark) })
    .clip(true)
  }

  @Builder
  introContent() {
    this.heroCard()

    Column({ space: 12 }) {
      this.featureRow('shield', '采用 PBKDF2-SHA256 与随机盐派生密钥，密码只保存在本机')
      this.featureRow('key', '连续输错 5 次后会进入冷却锁定，防止暴力尝试')
      this.featureRow('devices', '每次启动 NexaOsmium 时验证，保护你的设备与快捷启动')
    }
    .width('100%')
    .padding(16)
    .borderRadius(C.radius)
    .backgroundColor(C.cardSoft(this.isDark))
    .margin({ top: 14 })

    if (this.lockOn) {
      Column() {
        ValueRow({
          icon: 'key',
          title: '修改密码',
          isDark: this.isDark,
          onTap: () => this.start('verifyChange')
        })
        ValueRow({
          icon: 'unlock',
          title: '关闭应用锁',
          isDark: this.isDark,
          showDivider: false,
          onTap: () => this.start('verifyOff')
        })
      }
      .width('100%')
      .margin({ top: 20 })
      .borderRadius(C.radius)
      .backgroundColor(C.card(this.isDark))
      .border({ width: 0.6, color: C.line(this.isDark) })
      .clip(true)
    } else {
      Row({ space: 8 }) {
        Text(this.tr('开启应用锁'))
          .fontSize(TextStyles.body)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.inkFg(this.isDark))
          .layoutWeight(1)
        AppIcon({ name: 'arrowRight', iconSize: 17, color: C.inkFg(this.isDark), strokeWidth: 1.9 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 14 })
      .borderRadius(10)
      .backgroundColor(C.ink(this.isDark))
      .margin({ top: 20 })
      .onClick(() => this.start('setupNew'))
    }

    Row({ space: 6 }) {
      AppIcon({ name: 'info', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 1.9 })
      Text(this.tr('开启后，每次启动 NexaOsmium 都需要输入 4 位密码。密码只保存在本机，不会上传到服务器。'))
        .fontSize(TextStyles.tiny)
        .fontColor(C.text3(this.isDark))
        .lineHeight(16)
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 6, right: 6 })
    .margin({ top: 16 })
  }

  @Builder
  flowContent() {
    Column() {
      Stack() {
        AppIcon({ name: this.flowIcon(), iconSize: 22, color: C.text2(this.isDark), strokeWidth: 1.7 })
      }
      .width(52)
      .height(52)
      .borderRadius(10)
      .backgroundColor(C.fill(this.isDark))
      .border({ width: 0.6, color: C.line(this.isDark) })
      .margin({ top: 16 })

      Text(this.flowTitle())
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(C.text(this.isDark))
        .letterSpacing(-0.2)
        .margin({ top: 16 })

      Text(this.flowHint())
        .fontSize(TextStyles.body2)
        .fontColor(C.text3(this.isDark))
        .margin({ top: 6 })

      this.pinDots()

      Text(this.error.length > 0 ? this.error : ' ')
        .fontSize(TextStyles.caption)
        .fontColor(C.red)
        .height(20)
        .margin({ top: 12 })

      if (this.mode === 'verifyChange' || this.mode === 'verifyOff') {
        if (this.lockSeconds === 0 && this.remaining < AppLock.MAX_ATTEMPTS) {
          Text(this.trf('还可尝试 {0} 次', this.remaining.toString()))
            .fontSize(TextStyles.tiny)
            .fontColor(C.text3(this.isDark))
            .margin({ top: 2 })
        }
      }

      PinPad({
        isDark: this.isDark,
        inputEnabled: !this.busy && this.lockSeconds === 0,
        onDigit: (digit: string) => this.addDigit(digit),
        onDelete: () => this.removeDigit()
      })
        .margin({ top: 10 })

      Text(this.tr('取消'))
        .fontSize(TextStyles.body2)
        .fontColor(C.text2(this.isDark))
        .padding({ left: 20, right: 20, top: 10, bottom: 10 })
        .margin({ top: 14 })
        .onClick(() => this.start('intro'))
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      Row() {
        NavHeader({
          title: '应用锁',
          isDark: this.isDark,
          onBack: () => this.goBack()
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: Layout.topInset(this.pageWidth) })

      Scroll() {
        Column() {
          Row() {
            Column() {
              if (this.mode === 'intro') {
                this.introContent()
              } else {
                this.flowContent()
              }
            }
            .width('100%')
            .constraintSize({ maxWidth: Layout.formMax(this.pageWidth) })
            .padding({
              left: Layout.pagePadding(),
              right: Layout.pagePadding(),
              top: this.mode === 'intro' ? 12 : 0,
              bottom: this.mode === 'intro' ? 28 : 28
            })
            .alignItems(HorizontalAlign.Center)
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .justifyContent(this.mode === 'intro' ? FlexAlign.Start : FlexAlign.Center)
      }
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.Top)
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .linearGradient({ angle: 180, colors: C.pageGradient(this.isDark) })
    .onAreaChange((oldArea: Area, newArea: Area) => {
      this.pageWidth = Number(newArea.width);
    })
  }
}
