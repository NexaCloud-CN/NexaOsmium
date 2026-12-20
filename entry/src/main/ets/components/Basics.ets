import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';

/**
 * Full-width app bar used by the four root tabs. The band owns the horizontal
 * background while the inner row is clamped to the reading width, so tablets
 * keep the title aligned with the content column.
 */
@Component
export struct PageHeader {
  @Prop title: string = '';
  @Prop isDark: boolean = false;
  @Prop vpWidth: number = 360;
  @Prop topInset: number = 0;
  @Prop showAvatar: boolean = false;
  @Prop avatarText: string = 'O';
  @StorageLink('lang') lang: string = 'zh-Hans';

  @Builder
  emptyTrailing() {
  }

  @BuilderParam trailing: () => void = this.emptyTrailing;
  onAvatar: () => void = () => {
  };

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  build() {
    Row() {
      Row() {
        Row({ space: 12 }) {
          if (this.showAvatar) {
            Stack() {
              Stack() {
                AppIcon({ name: 'user', iconSize: 16, color: C.text2(this.isDark), strokeWidth: 1.8 })
              }
              .width(32)
              .height(32)
              .borderRadius(16)
              .backgroundColor(C.fill(this.isDark))
              .border({ width: 0.7, color: C.line(this.isDark) })
            }
            .width(38)
            .height(38)
            .onClick(() => this.onAvatar())
          }

          Text(this.tr(this.title))
            .fontSize(23)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.text(this.isDark))
            .letterSpacing(-0.3)
            .maxLines(1)
        }
        .layoutWeight(1)

        this.trailing()
      }
      .width('100%')
      .constraintSize({ maxWidth: Layout.contentMax(this.vpWidth) })
      .height(58)
      .padding({ left: 20, right: 16 })
    }
    .width('100%')
    .height(58 + this.topInset)
    .padding({ top: this.topInset })
    .justifyContent(FlexAlign.Center)
    .backgroundColor(Color.Transparent)
  }
}

/** Secondary-page header: back chevron + bold title, no filled surface. */
@Component
export struct NavHeader {
  @Prop title: string = '';
  @Prop isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  onBack: () => void = () => {
  };

  build() {
    Row({ space: 2 }) {
      Stack() {
        AppIcon({ name: 'arrowLeft', iconSize: 22, color: C.text(this.isDark), strokeWidth: 2 })
      }
      .width(40)
      .height(40)
      .margin({ left: -10 })
      .onClick(() => this.onBack())

      Text(this.tr(this.title))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(C.text(this.isDark))
        .letterSpacing(-0.2)
        .maxLines(1)

      Blank()
    }
    .width('100%')
    .height(56)
  }
}

@Component
export struct Avatar {
  @Prop label: string = 'O';
  @Prop avatarSize: number = 44;
  @Prop from: ResourceColor = '#2C2B27';
  @Prop to: ResourceColor = '#2C2B27';
  @Prop fg: ResourceColor = '#ECE8DD';
  @Prop ring: boolean = false;
  @Prop useIcon: boolean = false;

  build() {
    Stack() {
      if (this.useIcon) {
        AppIcon({
          name: 'user',
          iconSize: this.avatarSize * 0.46,
          color: this.fg,
          strokeWidth: 1.9
        })
      } else {
        Text(this.label)
          .fontSize(this.avatarSize * 0.38)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.fg)
      }
    }
    .width(this.avatarSize)
    .height(this.avatarSize)
    .borderRadius(this.avatarSize / 2)
    .backgroundColor(this.from)
    .border(this.ring ? { width: 2, color: '#33FFFFFF' } : { width: 0, color: Color.Transparent })
  }
}

@Component
export struct SectionHeader {
  @Prop title: string = '';
  @Prop action: string = '';
  @Prop isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  onAction: () => void = () => {
  };

  build() {
    Row({ space: 10 }) {
      Text(this.tr(this.title))
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor(C.text3(this.isDark))
        .letterSpacing(1.1)

      Row()
        .height(0.5)
        .layoutWeight(1)
        .backgroundColor(C.line(this.isDark))

      if (this.action.length > 0) {
        Text(this.tr(this.action))
          .fontSize(TextStyles.caption)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text2(this.isDark))
          .padding({ left: 8, right: 0, top: 4, bottom: 4 })
          .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .height(26)
    .margin({ bottom: 10 })
  }
}

@Component
export struct Pill {
  @Prop text: string = '';
  @Prop fg: ResourceColor = '#85827A';
  @Prop bg: ResourceColor = '#262521';
  @Prop icon: string = '';
  @Prop dot: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  build() {
    Row({ space: 4 }) {
      if (this.dot) {
        Circle()
          .width(5)
          .height(5)
          .fill(this.fg)
      }
      if (this.icon.length > 0) {
        AppIcon({ name: this.icon, iconSize: 11, color: this.fg, strokeWidth: 2 })
      }
      Text(this.tr(this.text))
        .fontSize(TextStyles.tiny)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.fg)
    }
    .padding({ left: 6, right: 6, top: 2, bottom: 2 })
    .borderRadius(4)
    .backgroundColor(this.bg)
  }
}

@Component
export struct IconButton {
  @Prop icon: string = 'more';
  @Prop buttonSize: number = 40;
  @Prop iconSize: number = 22;
  @Prop fg: ResourceColor = '#171613';
  @Prop bg: ResourceColor = '#00000000';
  @Prop strokeWidth: number = 1.8;
  onTap: () => void = () => {
  };

  build() {
    Stack() {
      AppIcon({ name: this.icon, iconSize: this.iconSize, color: this.fg, strokeWidth: this.strokeWidth })
    }
    .width(this.buttonSize)
    .height(this.buttonSize)
    .borderRadius(this.buttonSize / 2)
    .backgroundColor(this.bg)
    .onClick(() => this.onTap())
  }
}

@Component
export struct GradientButton {
  @Prop label: string = '';
  @Prop icon: string = '';
  @Prop from: ResourceColor = '#1B1A17';
  @Prop to: ResourceColor = '#1B1A17';
  @Prop buttonHeight: number = 50;
  @Prop isEnabled: boolean = true;
  @Prop loading: boolean = false;
  @Prop isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  onTap: () => void = () => {
  };

  build() {
    Row({ space: 7 }) {
      if (this.loading) {
        LoadingProgress()
          .width(19)
          .height(19)
          .color(this.isEnabled ? C.inkFg(this.isDark) : C.text3(this.isDark))
      } else if (this.icon.length > 0) {
        AppIcon({
          name: this.icon,
          iconSize: 18,
          color: this.isEnabled && !this.loading ? C.inkFg(this.isDark) : C.text3(this.isDark),
          strokeWidth: 2
        })
      }
      Text(this.tr(this.loading ? '请稍候' : this.label))
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.isEnabled && !this.loading ? C.inkFg(this.isDark) : C.text3(this.isDark))
        .letterSpacing(0.2)
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height(this.buttonHeight)
    .borderRadius(10)
    .backgroundColor(this.isEnabled && !this.loading ? C.ink(this.isDark) : C.fill(this.isDark))
    .onClick(() => {
      if (this.isEnabled && !this.loading) {
        this.onTap();
      }
    })
  }
}

@Component
export struct EmptyState {
  @Prop icon: string = 'devices';
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop action: string = '';
  @Prop accent: string = '';
  @Prop isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  onAction: () => void = () => {
  };

  build() {
    Column({ space: 0 }) {
      Stack() {
        AppIcon({
          name: this.icon,
          iconSize: 25,
          color: C.text2(this.isDark),
          strokeWidth: 1.6
        })
      }
      .width(52)
      .height(52)
      .borderRadius(12)
      .backgroundColor(C.fill(this.isDark))
      .border({ width: 0.7, color: C.line(this.isDark) })

      Text(this.tr(this.title))
        .fontSize(17)
        .fontWeight(FontWeight.Medium)
        .fontColor(C.text(this.isDark))
        .margin({ top: 16 })

      if (this.subtitle.length > 0) {
        Text(this.tr(this.subtitle))
          .fontSize(TextStyles.body2)
          .fontColor(C.text3(this.isDark))
          .textAlign(TextAlign.Center)
          .lineHeight(22)
          .maxLines(3)
          .margin({ top: 8 })
          .padding({ left: 8, right: 8 })
      }

      if (this.action.length > 0) {
        Text(this.tr(this.action))
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.inkFg(this.isDark))
          .height(40)
          .padding({ left: 20, right: 20 })
          .backgroundColor(C.ink(this.isDark))
          .borderRadius(8)
          .margin({ top: 20 })
          .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .padding({ left: 22, right: 22, top: 30, bottom: 30 })
    .borderRadius(C.radius)
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.7, color: C.line(this.isDark) })
  }
}

@Component
export struct StatBlock {
  @Prop value: string = '';
  @Prop label: string = '';
  @Prop accent: ResourceColor = '#FFFFFF';
  @Prop isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  build() {
    Column({ space: 2 }) {
      Text(this.value)
        .fontSize(22)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.accent)
      Text(this.tr(this.label))
        .fontSize(TextStyles.tiny)
        .fontColor(C.text3(this.isDark))
    }
    .alignItems(HorizontalAlign.Start)
  }
}

@Component
export struct DividerLine {
  @Prop isDark: boolean = false;
  @Prop inset: number = 0;

  build() {
    Divider()
      .strokeWidth(0.5)
      .color(C.line(this.isDark))
      .margin({ left: this.inset, right: this.inset })
  }
}

/** Android-style switch row: 56vp, 20vp icon, title, switch. */
@Component
export struct ToggleRow {
  @Prop icon: string = 'settings';
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop accent: ResourceColor = C.brand;
  @Prop isOn: boolean = false;
  @Prop isDark: boolean = false;
  @Prop showDivider: boolean = true;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  onToggle: (value: boolean) => void = () => {
  };

  build() {
    Column() {
      Row({ space: 14 }) {
        AppIcon({ name: this.icon, iconSize: 20, color: C.text2(this.isDark), strokeWidth: 1.8 })

        Text(this.tr(this.title))
          .fontSize(TextStyles.body)
          .fontColor(C.text(this.isDark))
          .layoutWeight(1)
          .maxLines(1)

        Toggle({ type: ToggleType.Switch, isOn: this.isOn })
          .selectedColor(C.ink(this.isDark))
          .switchPointColor(C.inkFg(this.isDark))
          .width(48)
          .height(28)
          .onChange((value: boolean) => this.onToggle(value))
      }
      .width('100%')
      .height(this.subtitle.length > 0 ? 62 : 56)
      .padding({ left: 16, right: 14 })

      if (this.showDivider) {
        Divider()
          .strokeWidth(0.5)
          .color(C.line(this.isDark))
          .margin({ left: 50, right: 16 })
      }
    }
    .width('100%')
  }
}

/** Android-style value row: icon, title, trailing value + chevron. */
@Component
export struct ValueRow {
  @Prop icon: string = 'settings';
  @Prop title: string = '';
  @Prop value: string = '';
  @Prop accent: ResourceColor = C.brand;
  @Prop isDark: boolean = false;
  @Prop showDivider: boolean = true;
  @Prop danger: boolean = false;
  @Prop showChevron: boolean = true;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  onTap: () => void = () => {
  };

  build() {
    Column() {
      Row({ space: 12 }) {
        AppIcon({
          name: this.icon,
          iconSize: 20,
          color: this.danger ? C.red : C.text2(this.isDark),
          strokeWidth: 1.8
        })

        Text(this.tr(this.title))
          .fontSize(TextStyles.body)
          .fontColor(this.danger ? C.red : C.text(this.isDark))
          .flexShrink(0)
          .constraintSize({ maxWidth: '58%' })
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        if (this.value.length > 0) {
          Text(this.tr(this.value))
            .fontSize(TextStyles.body2)
            .fontColor(C.text3(this.isDark))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .textAlign(TextAlign.End)
            .layoutWeight(1)
        } else {
          Blank()
        }

        if (this.danger) {
          // destructive rows have no chevron
        } else if (this.showChevron) {
          AppIcon({ name: 'chevronRight', iconSize: 17, color: C.text4(this.isDark), strokeWidth: 2 })
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 14 })
      .onClick(() => this.onTap())

      if (this.showDivider) {
        Divider()
          .strokeWidth(0.5)
          .color(C.line(this.isDark))
          .margin({ left: 50, right: 16 })
      }
    }
    .width('100%')
  }
}

@Component
export struct SliderRow {
  @Prop icon: string = 'settings';
  @Prop title: string = '';
  @Prop valueText: string = '';
  @Prop value: number = 0;
  @Prop minValue: number = 0;
  @Prop maxValue: number = 100;
  @Prop step: number = 1;
  @Prop accent: ResourceColor = C.brand;
  @Prop isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  onValue: (value: number) => void = () => {
  };

  build() {
    Column({ space: 4 }) {
      Row({ space: 14 }) {
        AppIcon({ name: this.icon, iconSize: 20, color: C.text2(this.isDark), strokeWidth: 1.8 })

        Text(this.tr(this.title))
          .fontSize(TextStyles.body)
          .fontColor(C.text(this.isDark))
          .layoutWeight(1)

        Text(this.tr(this.valueText))
          .fontSize(TextStyles.body2)
          .fontColor(C.text2(this.isDark))
      }
      .width('100%')

      Slider({
        value: this.value,
        min: this.minValue,
        max: this.maxValue,
        step: this.step,
        style: SliderStyle.OutSet
      })
        .width('100%')
        .selectedColor(C.text(this.isDark))
        .blockColor(C.text(this.isDark))
        .trackColor(C.fillStrong(this.isDark))
        .onChange((next: number) => this.onValue(next))
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 10 })
  }
}
