import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { T, Languages, LangOption } from '../common/I18n';
import { DeviceForms, DeviceFormOption, Layout } from '../common/Layout';
import { Store } from '../services/Store';

/**
 * First-launch onboarding: global language picker -> device form.
 *
 * Language changes apply immediately through AppStorage, and the chosen device
 * form is persisted so the shell can adapt its layout (desktop forms get a
 * Windows-style sidebar) on every following launch.
 */
@Component
export struct Onboarding {
  @Prop isDark: boolean = false;
  onDone: () => void = () => {
  };
  @StorageLink('lang') lang: string = 'zh-Hans';

  @State private step: number = 0;
  @State private query: string = '';
  @State private selectedForm: string = 'phone';
  @State private pageWidth: number = 360;

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  aboutToAppear(): void {
    this.selectedForm = DeviceForms.normalize(this.lang.length > 0 ? 'phone' : 'phone');
    const saved = AppStorage.get<string>('deviceForm');
    if (saved !== undefined && saved.length > 0) {
      this.selectedForm = DeviceForms.normalize(saved);
    }
  }

  private visible(): LangOption[] {
    const needle = this.query.trim().toLowerCase();
    if (needle.length === 0) {
      return Languages.all;
    }
    const result: LangOption[] = [];
    for (let i = 0; i < Languages.all.length; i++) {
      const option = Languages.all[i];
      if (option.native.toLowerCase().indexOf(needle) >= 0 ||
        option.english.toLowerCase().indexOf(needle) >= 0 ||
        option.code.toLowerCase().indexOf(needle) >= 0 ||
        option.region.toLowerCase().indexOf(needle) >= 0) {
        result.push(option);
      }
    }
    return result;
  }

  private selectLanguage(code: string): void {
    AppStorage.setOrCreate('lang', code);
    AppStorage.setOrCreate('langExplicit', true);
    Store.setString('lang', code);
    Store.setBool('langExplicit', true);
    this.lang = code;
  }

  private finish(): void {
    Store.setDeviceForm(DeviceForms.normalize(this.selectedForm));
    Store.completeOnboarding();
    this.onDone();
  }

  private stepBack(): void {
    if (this.step > 0) {
      this.step = this.step - 1;
    }
  }

  @Builder
  topBar() {
    Row({ space: 10 }) {
      if (this.step > 0) {
        Stack() {
          AppIcon({ name: 'arrowLeft', iconSize: 19, color: C.text(this.isDark), strokeWidth: 1.9 })
        }
        .width(38)
        .height(38)
        .borderRadius(10)
        .backgroundColor(C.fill(this.isDark))
        .onClick(() => this.stepBack())
      } else {
        Image($r('app.media.nexa_logo'))
          .width(38)
          .height(38)
          .objectFit(ImageFit.Contain)
          .borderRadius(11)
      }

      Text('NexaOsmium')
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(C.text(this.isDark))
        .letterSpacing(0.2)

      Blank()

      Row({ space: 6 }) {
        ForEach([0, 1], (index: number) => {
          Row()
            .width(this.step === index ? 22 : 7)
            .height(3)
            .borderRadius(2)
            .backgroundColor(this.step === index ? C.text(this.isDark) : C.lineStrong(this.isDark))
            .animation({ duration: 220, curve: Curve.EaseOut })
        }, (index: number) => index.toString())
      }
    }
    .width('100%')
    .height(44)
  }

  @Builder
  languageStep() {
    Column() {
      Text(this.tr('选择语言'))
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor(C.text(this.isDark))
        .width('100%')
        .margin({ top: 22 })

      Text(this.tr('选择界面语言，稍后可在设置中随时修改'))
        .fontSize(TextStyles.body2)
        .fontColor(C.text3(this.isDark))
        .width('100%')
        .margin({ top: 8, bottom: 18 })

      Search({ value: this.query, placeholder: this.tr('搜索语言') })
        .width('100%')
        .height(44)
        .borderRadius(10)
        .backgroundColor(C.fill(this.isDark))
        .placeholderColor(C.text3(this.isDark))
        .placeholderFont({ size: TextStyles.body2 })
        .fontColor(C.text(this.isDark))
        .textFont({ size: TextStyles.body2 })
        .onChange((value: string) => {
          this.query = value;
        })

      Column() {
        if (this.visible().length === 0) {
          Text(this.tr('没有匹配的语言'))
            .fontSize(TextStyles.caption)
            .fontColor(C.text3(this.isDark))
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ top: 24, bottom: 24 })
        }
        ForEach(this.visible(), (option: LangOption, index: number) => {
          this.languageRow(option.code, option.native, option.english + ' · ' + option.region,
            index === this.visible().length - 1)
        }, (option: LangOption) => option.code)
      }
      .width('100%')
      .margin({ top: 14 })
      .borderRadius(C.radius)
      .backgroundColor(C.card(this.isDark))
      .border({ width: 0.5, color: C.line(this.isDark) })
      .clip(true)

      Row() {
        Text(this.tr('继续'))
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.inkFg(this.isDark))
          .letterSpacing(0.2)
          .layoutWeight(1)
        AppIcon({ name: 'arrowRight', iconSize: 18, color: C.inkFg(this.isDark), strokeWidth: 2 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 18, right: 18 })
      .borderRadius(10)
      .backgroundColor(C.ink(this.isDark))
      .margin({ top: 18, bottom: 12 })
      .onClick(() => {
        this.step = 1;
      })
    }
    .width('100%')
  }

  @Builder
  languageRow(code: string, nativeName: string, detail: string, last: boolean) {
    Row({ space: 12 }) {
      Column({ space: 2 }) {
        Text(nativeName)
          .fontSize(TextStyles.body)
          .fontWeight(this.lang === code ? FontWeight.Medium : FontWeight.Normal)
          .fontColor(C.text(this.isDark))
        Text(detail)
          .fontSize(TextStyles.tiny)
          .fontColor(C.text3(this.isDark))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      SelectionRing({ selected: this.lang === code, isDark: this.isDark })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(this.lang === code ? C.inkSoft(this.isDark) : Color.Transparent)
    .border({
      width: { bottom: last ? 0 : 0.5 },
      color: C.line(this.isDark)
    })
    .onClick(() => this.selectLanguage(code))
  }

  @Builder
  formStep() {
    Column() {
      Text(this.tr('选择设备形态'))
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor(C.text(this.isDark))
        .width('100%')
        .margin({ top: 22 })

      Text(this.tr('请选择你当前使用的设备形态，界面会据此自适应布局，后续可在设置中修改'))
        .fontSize(TextStyles.body2)
        .fontColor(C.text3(this.isDark))
        .lineHeight(22)
        .width('100%')
        .margin({ top: 8, bottom: 18 })

      Column({ space: 10 }) {
        ForEach(DeviceForms.all, (option: DeviceFormOption) => {
          Row({ space: 14 }) {
            Stack() {
              AppIcon({
                name: option.icon,
                iconSize: 22,
                color: this.selectedForm === option.id ? C.text(this.isDark) : C.text3(this.isDark),
                strokeWidth: 1.8
              })
            }
            .width(44)
            .height(44)
            .borderRadius(10)
            .backgroundColor(C.fill(this.isDark))

            Column({ space: 3 }) {
              Text(this.tr(option.label))
                .fontSize(TextStyles.body)
                .fontWeight(this.selectedForm === option.id ? FontWeight.Medium : FontWeight.Normal)
                .fontColor(C.text(this.isDark))
              Text(this.tr(option.desc))
                .fontSize(TextStyles.tiny)
                .fontColor(C.text3(this.isDark))
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            SelectionRing({ selected: this.selectedForm === option.id, isDark: this.isDark })
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 13, bottom: 13 })
          .borderRadius(C.radius)
          .backgroundColor(this.selectedForm === option.id ? C.inkSoft(this.isDark) : C.card(this.isDark))
          .border({
            width: this.selectedForm === option.id ? 1.2 : 0.6,
            color: this.selectedForm === option.id ? C.text(this.isDark) : C.line(this.isDark)
          })
          .onClick(() => {
            this.selectedForm = option.id;
          })
        }, (option: DeviceFormOption) => option.id)
      }
      .width('100%')

      Row() {
        Text(this.tr('完成并进入 NexaOsmium'))
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.inkFg(this.isDark))
          .letterSpacing(0.2)
          .layoutWeight(1)
        AppIcon({ name: 'arrowRight', iconSize: 18, color: C.inkFg(this.isDark), strokeWidth: 2 })
      }
      .width('100%')
      .height(50)
      .padding({ left: 18, right: 18 })
      .borderRadius(10)
      .backgroundColor(C.ink(this.isDark))
      .margin({ top: 20, bottom: 12 })
      .onClick(() => this.finish())
    }
    .width('100%')
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(C.bg(this.isDark))

      Scroll() {
        Row() {
          Column() {
            this.topBar()

            if (this.step === 0) {
              this.languageStep()
            } else {
              this.formStep()
            }
          }
          .width('100%')
          .constraintSize({ maxWidth: 520 })
          .padding({ left: 22, right: 22, top: 10, bottom: 28 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .height('100%')
      .padding({ top: Layout.topInset(this.pageWidth) })
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .onAreaChange((oldArea: Area, newArea: Area) => {
      this.pageWidth = Number(newArea.width);
    })
  }
}

/**
 * Reactive selection ring. Using a dedicated @Component keeps the selected dot
 * in sync when the bound state changes (a by-value @Builder parameter does not
 * refresh on state updates).
 */
@Component
struct SelectionRing {
  @Prop selected: boolean = false;
  @Prop isDark: boolean = false;

  build() {
    Stack({ alignContent: Alignment.Center }) {
      if (this.selected) {
        Column()
          .width(10)
          .height(10)
          .borderRadius(5)
          .backgroundColor(C.ink(this.isDark))
      }
    }
    .width(21)
    .height(21)
    .borderRadius(11)
    .border({ width: 1.4, color: this.selected ? C.ink(this.isDark) : C.lineStrong(this.isDark) })
    .backgroundColor(Color.Transparent)
  }
}
