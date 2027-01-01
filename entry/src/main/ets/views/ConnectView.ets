import { promptAction } from '@kit.ArkUI';
import { pasteboard } from '@kit.BasicServicesKit';
import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';
import { HistoryEntry } from '../models/Models';
import { DeviceIdentity } from '../services/DeviceIdentity';
import { Store } from '../services/Store';
import { GradientButton, IconButton, PageHeader } from '../components/Basics';

/**
 * Manual connection: on desktop the form and recent connections sit side by
 * side; on phones they stack in a single column.
 */
@Component
export struct ConnectView {
  @Link isDark: boolean;
  @Link history: HistoryEntry[];
  @Prop vpWidth: number = 360;
  onConnect: (deviceId: string, accessCode: string, sameAccount: boolean, viewOnly: boolean) => void = () => {
  };
  onScan: () => void = () => {
  };
  onRemoveHistory: (entry: HistoryEntry) => void = () => {
  };

  onClearHistory: () => void = () => {
  };

  @State idInput: string = '';
  @State accessCode: string = '';
  @State showAccess: boolean = false;
  @State viewOnly: boolean = false;
  @State remember: boolean = true;
  @StorageLink('lang') lang: string = 'zh-Hans';

  aboutToAppear(): void {
    this.remember = Store.getBool('remember_access', true);
    if (this.remember) {
      const saved = Store.getString('saved_access_code', '');
      if (saved.length > 0 && this.accessCode.length === 0) {
        this.accessCode = saved;
      }
    }
  }

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  private pretty(raw: string): string {
    const digits = DeviceIdentity.normalize(raw);
    let out = '';
    for (let i = 0; i < digits.length; i++) {
      if (i === 3 || i === 6) {
        out += ' ';
      }
      out += digits.charAt(i);
    }
    return out;
  }

  private ready(): boolean {
    return this.idInput.length === 9;
  }

  private wide(): boolean {
    return this.vpWidth >= 960;
  }

  private fieldHeight(): number {
    return Layout.isDesktopForm() ? 38 : 46;
  }

  private toast(message: string): void {
    promptAction.showToast({ message: message, duration: 1800 });
  }

  private pasteCode(): void {
    try {
      pasteboard.getSystemPasteboard().getData().then((data: pasteboard.PasteData) => {
        const text = data.getPrimaryText();
        const digits = DeviceIdentity.normalize(text);
        this.idInput = digits.length > 9 ? digits.substring(0, 9) : digits;
      }).catch(() => {
        this.toast(this.tr('无法读取剪贴板'));
      });
    } catch (e) {
      this.toast(this.tr('无法读取剪贴板'));
    }
  }

  private toggleRemember(): void {
    this.remember = !this.remember;
    Store.setBool('remember_access', this.remember);
    if (!this.remember) {
      Store.setString('saved_access_code', '');
      this.toast(this.tr('已关闭访问密码记忆'));
    } else {
      if (this.accessCode.length > 0) {
        Store.setString('saved_access_code', this.accessCode);
      }
      this.toast(this.tr('已记住访问密码'));
    }
  }

  private submit(): void {
    if (!this.ready()) {
      this.toast(this.tr('请输入 9 位设备码'));
      return;
    }
    if (this.remember && this.accessCode.length > 0) {
      Store.setString('saved_access_code', this.accessCode);
    }
    this.onConnect(this.idInput, this.accessCode, this.accessCode.length === 0, this.viewOnly);
  }

  @Builder
  fieldLabel(text: string) {
    Text(this.tr(text))
      .fontSize(13)
      .fontWeight(FontWeight.Medium)
      .fontColor(C.text2(this.isDark))
      .width('100%')
  }

  @Builder
  formCard() {
    Column() {
      this.fieldLabel('设备码')
      Row() {
        TextInput({ placeholder: this.tr('9位设备码'), text: this.pretty(this.idInput) })
          .placeholderColor(C.text3(this.isDark))
          .fontColor(C.text(this.isDark))
          .fontSize(TextStyles.body)
          .letterSpacing(1.2)
          .backgroundColor(Color.Transparent)
          .padding({ left: 12, right: 0 })
          .height(this.fieldHeight())
          .layoutWeight(1)
          .maxLength(11)
          .onChange((value: string) => {
            const digits = DeviceIdentity.normalize(value);
            this.idInput = digits.length > 9 ? digits.substring(0, 9) : digits;
          })

        Stack() {
          AppIcon({ name: 'copy', iconSize: 17, color: C.text3(this.isDark), strokeWidth: 1.8 })
        }
        .width(36)
        .height(36)
        .hoverEffect(HoverEffect.Highlight)
        .onClick(() => this.pasteCode())
      }
      .width('100%')
      .height(this.fieldHeight())
      .margin({ top: 6 })
      .borderRadius(C.radiusSmall)
      .backgroundColor(C.card(this.isDark))
      .border({ width: 0.8, color: C.lineStrong(this.isDark) })

      Text(this.tr('在主机端可以查看 9 位设备码'))
        .fontSize(TextStyles.caption)
        .fontColor(C.text3(this.isDark))
        .width('100%')
        .margin({ top: 6 })

      Column() {
        this.fieldLabel('访问密码')
      }
      .width('100%')
      .margin({ top: 18 })

      Row() {
        TextInput({ placeholder: this.tr('访问密码'), text: this.accessCode })
          .placeholderColor(C.text3(this.isDark))
          .fontColor(C.text(this.isDark))
          .fontSize(TextStyles.body)
          .backgroundColor(Color.Transparent)
          .padding({ left: 12, right: 0 })
          .height(this.fieldHeight())
          .layoutWeight(1)
          .type(this.showAccess ? InputType.Normal : InputType.Password)
          .showPasswordIcon(false)
          .onChange((value: string) => {
            this.accessCode = value;
          })

        Stack() {
          AppIcon({
            name: this.showAccess ? 'eye' : 'eyeOff',
            iconSize: 17,
            color: C.text3(this.isDark),
            strokeWidth: 1.8
          })
        }
        .width(36)
        .height(36)
        .hoverEffect(HoverEffect.Highlight)
        .onClick(() => {
          this.showAccess = !this.showAccess;
        })
      }
      .width('100%')
      .height(this.fieldHeight())
      .margin({ top: 6 })
      .borderRadius(C.radiusSmall)
      .backgroundColor(C.card(this.isDark))
      .border({ width: 0.8, color: C.lineStrong(this.isDark) })

      Divider()
        .strokeWidth(0.5)
        .color(C.line(this.isDark))
        .margin({ top: 18 })

      Row({ space: 12 }) {
        Column({ space: 2 }) {
          Text(this.tr('仅观看'))
            .fontSize(TextStyles.body2 + 1)
            .fontColor(C.text(this.isDark))
          Text(this.tr('只看画面，不发送操作'))
            .fontSize(TextStyles.caption)
            .fontColor(C.text3(this.isDark))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.viewOnly })
          .selectedColor(C.ink(this.isDark))
          .switchPointColor(C.inkFg(this.isDark))
          .width(44)
          .height(26)
          .onChange((value: boolean) => {
            this.viewOnly = value;
          })
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 })

      Row({ space: 12 }) {
        Column({ space: 2 }) {
          Text(this.tr('记住访问密码'))
            .fontSize(TextStyles.body2 + 1)
            .fontColor(C.text(this.isDark))
          Text(this.tr('下次打开时自动填入'))
            .fontSize(TextStyles.caption)
            .fontColor(C.text3(this.isDark))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.remember })
          .selectedColor(C.ink(this.isDark))
          .switchPointColor(C.inkFg(this.isDark))
          .width(44)
          .height(26)
          .onChange((value: boolean) => {
            if (value !== this.remember) {
              this.toggleRemember();
            }
          })
      }
      .width('100%')
      .padding({ bottom: 12 })

      if (this.wide()) {
        Row() {
          Blank()
          Column() {
            GradientButton({
              label: '连接',
              buttonHeight: 34,
              isEnabled: this.ready(),
              isDark: this.isDark,
              onTap: () => this.submit()
            })
          }
          .width(104)
        }
        .width('100%')
        .margin({ top: 6 })
      } else {
        GradientButton({
          label: '连接',
          buttonHeight: 44,
          isEnabled: this.ready(),
          isDark: this.isDark,
          onTap: () => this.submit()
        })
          .margin({ top: 6 })
      }
    }
    .width('100%')
    .padding(18)
    .borderRadius(Layout.cardRadius())
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.8, color: C.line(this.isDark) })
  }

  @Builder
  historyRow(entry: HistoryEntry) {
    Row({ space: 12 }) {
      Stack() {
        AppIcon({ name: 'monitor', iconSize: 19, color: C.text2(this.isDark), strokeWidth: 1.7 })
      }
      .width(32)
      .height(32)
      .borderRadius(C.radiusSmall)
      .backgroundColor(C.fill(this.isDark))

      Column({ space: 3 }) {
        Text(entry.deviceName.length > 0 ? entry.deviceName : this.tr('远程设备'))
          .fontSize(TextStyles.body2 + 1)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text(this.isDark))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row({ space: 6 }) {
          Text(DeviceIdentity.format(entry.deviceId))
            .fontSize(TextStyles.caption)
            .fontColor(C.text3(this.isDark))

          if (entry.accessCode.length === 0) {
            Text(this.tr('免密'))
              .fontSize(10)
              .fontColor(C.text2(this.isDark))
              .padding({ left: 5, right: 5, top: 1, bottom: 1 })
              .borderRadius(4)
              .backgroundColor(C.fill(this.isDark))
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Stack() {
        AppIcon({ name: 'x', iconSize: 14, color: C.text3(this.isDark), strokeWidth: 2 })
      }
      .width(32)
      .height(32)
      .borderRadius(C.radiusSmall)
      .hoverEffect(HoverEffect.Highlight)
      .onClick(() => this.onRemoveHistory(entry))
    }
    .width('100%')
    .height(56)
    .padding({ left: 14, right: 8 })
    .hoverEffect(HoverEffect.Highlight)
    .onClick(() => {
      this.idInput = entry.deviceId;
      this.accessCode = entry.accessCode;
      this.onConnect(entry.deviceId, entry.accessCode, entry.accessCode.length === 0, false);
    })
  }

  @Builder
  historySection() {
    Column() {
      Row() {
        Text(this.tr('最近连接'))
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text2(this.isDark))
        Blank()
        if (this.history.length > 0) {
          Text(this.tr('清空'))
            .fontSize(TextStyles.caption)
            .fontColor(C.brandInk(this.isDark))
            .padding({ left: 8, right: 2, top: 4, bottom: 4 })
            .onClick(() => this.onClearHistory())
        }
      }
      .width('100%')
      .height(28)
      .margin({ bottom: 6 })

      if (this.history.length === 0) {
        Column({ space: 8 }) {
          AppIcon({ name: 'history', iconSize: 24, color: C.text4(this.isDark), strokeWidth: 1.6 })
          Text(this.tr('暂无连接记录'))
            .fontSize(TextStyles.body2)
            .fontColor(C.text3(this.isDark))
        }
        .width('100%')
        .height(136)
        .justifyContent(FlexAlign.Center)
        .borderRadius(Layout.cardRadius())
        .backgroundColor(C.card(this.isDark))
        .border({ width: 0.8, color: C.line(this.isDark) })
      } else {
        Column() {
          ForEach(this.history, (entry: HistoryEntry, index: number) => {
            this.historyRow(entry)
            if (index < this.history.length - 1) {
              Divider()
                .strokeWidth(0.5)
                .color(C.line(this.isDark))
                .margin({ left: 64, right: 14 })
            }
          }, (entry: HistoryEntry) => entry.deviceId + '|' + entry.accessCode + '|' + entry.sameAccount)
        }
        .width('100%')
        .borderRadius(Layout.cardRadius())
        .backgroundColor(C.card(this.isDark))
        .border({ width: 0.8, color: C.line(this.isDark) })
        .clip(true)
      }
    }
    .width('100%')
  }

  build() {
    Column() {
      PageHeader({
        title: '连接',
        isDark: this.isDark,
        vpWidth: this.vpWidth,
        topInset: Layout.topInset(this.vpWidth),
        trailing: (): void => {
          IconButton({
            icon: 'qr',
            buttonSize: 36,
            iconSize: 20,
            fg: C.text2(this.isDark),
            onTap: () => this.onScan()
          })
        }
      })

      Scroll() {
        Row() {
          if (this.wide()) {
            Row({ space: 20 }) {
              Column() {
                this.formCard()
              }
              .width(400)

              Column() {
                this.historySection()
              }
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
          } else {
            Column() {
              this.formCard()
              Column() {
                this.historySection()
              }
              .margin({ top: 24 })
            }
            .width('100%')
          }
        }
        .width('100%')
        .constraintSize({ maxWidth: Layout.contentMax(this.vpWidth) })
        .padding({ left: Layout.pagePadding(), right: Layout.pagePadding(), top: 8, bottom: Layout.isDesktopForm() ? 48 : 24 })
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
  }
}
