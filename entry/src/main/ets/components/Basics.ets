import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';

/**
 * Page title row shared by the four root views. On desktop it aligns with the
 * content column and drops the mobile status-bar inset, because the shell's
 * title bar already handles the window chrome.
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

  private effectiveInset(): number {
    return Layout.isDesktopForm() ? 0 : this.topInset;
  }

  build() {
    Row() {
      Row({ space: 12 }) {
        if (this.showAvatar && !Layout.isDesktopForm()) {
          Stack() {
            AppIcon({ name: 'user', iconSize: 16, color: C.text2(this.isDark), strokeWidth: 1.8 })
          }
          .width(34)
          .height(34)
          .borderRadius(17)
          .backgroundColor(C.fill(this.isDark))
          .onClick(() => this.onAvatar())
        }

        Text(this.tr(this.title))
          .fontSize(Layout.isDesktopForm() ? 26 : 28)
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
    .height((Layout.isDesktopForm() ? 66 : 62) + this.effectiveInset())
    .padding({
      left: Layout.pagePadding(),
      right: Layout.pagePadding(),
      top: this.effectiveInset()
    })
  }
}

/** Secondary-page header: back button + title, aligned to a single column. */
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
    Row({ space: 4 }) {
      Stack() {
        AppIcon({ name: 'arrowLeft', iconSize: 20, color: C.text(this.isDark), strokeWidth: 2 })
      }
      .width(36)
      .height(36)
      .borderRadius(C.radiusSmall)
      .margin({ left: -8 })
      .hoverEffect(HoverEffect.Highlight)
      .onClick(() => this.onBack())

      Text(this.tr(this.title))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(C.text(this.isDark))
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
  @Prop from: ResourceColor = '#0A59F7';
  @Prop to: ResourceColor = '#0A59F7';
  @Prop fg: ResourceColor = '#FFFFFF';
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

/** Settings-style section label. Quiet, left aligned, no rule across the page. */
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
    Row({ space: 8 }) {
      Text(this.tr(this.title))
        .fontSize(TextStyles.body2)
        .fontWeight(FontWeight.Medium)
        .fontColor(C.text3(this.isDark))

      Blank()

      if (this.action.length > 0) {
        Text(this.tr(this.action))
          .fontSize(TextStyles.caption)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.brandInk(this.isDark))
          .padding({ left: 8, right: 0, top: 4, bottom: 4 })
          .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .height(28)
    .margin({ bottom: 6 })
  }
}

@Component
export struct Pill {
  @Prop text: string = '';
  @Prop fg: ResourceColor = '#8A8A8A';
  @Prop bg: ResourceColor = '#EDEDED';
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
  @Prop buttonSize: number = 32;
  @Prop iconSize: number = 19;
  @Prop fg: ResourceColor = '#1B1B1B';
  @Prop bg: ResourceColor = '#00000000';
  @Prop strokeWidth: number = 1.8;
  onTap: () => void = () => {
  };

  private hitSize(): number {
    if (!Layout.isDesktopForm() && this.buttonSize < 40) {
      return 40;
    }
    return this.buttonSize;
  }

  build() {
    Stack() {
      AppIcon({ name: this.icon, iconSize: this.iconSize, color: this.fg, strokeWidth: this.strokeWidth })
    }
    .width(this.hitSize())
    .height(this.hitSize())
    .borderRadius(C.radiusSmall)
    .backgroundColor(this.bg)
    .hoverEffect(HoverEffect.Highlight)
    .onClick(() => this.onTap())
  }
}

/** Primary action: accent fill, 8vp radius, HarmonyOS 44vp touch height. */
@Component
export struct GradientButton {
  @Prop label: string = '';
  @Prop icon: string = '';
  @Prop from: ResourceColor = '#0A59F7';
  @Prop to: ResourceColor = '#0A59F7';
  @Prop buttonHeight: number = 40;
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
          .width(18)
          .height(18)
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
        .fontSize(TextStyles.body)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.isEnabled && !this.loading ? C.inkFg(this.isDark) : C.text3(this.isDark))
    }
    .justifyContent(FlexAlign.Center)
    .width('100%')
    .height(this.buttonHeight)
    .borderRadius(C.radiusSmall)
    .backgroundColor(this.isEnabled && !this.loading ? C.ink(this.isDark) : C.fill(this.isDark))
    .hoverEffect(HoverEffect.Highlight)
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
      AppIcon({
        name: this.icon,
        iconSize: 30,
        color: C.text3(this.isDark),
        strokeWidth: 1.5
      })

      Text(this.tr(this.title))
        .fontSize(TextStyles.body)
        .fontWeight(FontWeight.Medium)
        .fontColor(C.text(this.isDark))
        .margin({ top: 14 })

      if (this.subtitle.length > 0) {
        Text(this.tr(this.subtitle))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
          .textAlign(TextAlign.Center)
          .lineHeight(20)
          .maxLines(3)
          .margin({ top: 6 })
          .padding({ left: 8, right: 8 })
      }

      if (this.action.length > 0) {
        Text(this.tr(this.action))
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.inkFg(this.isDark))
          .height(36)
          .padding({ left: 18, right: 18 })
          .backgroundColor(C.ink(this.isDark))
          .borderRadius(C.radiusSmall)
          .margin({ top: 18 })
          .hoverEffect(HoverEffect.Highlight)
          .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 32, bottom: 32 })
    .borderRadius(Layout.cardRadius())
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.8, color: C.line(this.isDark) })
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

/** Settings row with icon, title, optional description and a switch. */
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
        AppIcon({ name: this.icon, iconSize: 20, color: C.text2(this.isDark), strokeWidth: 1.7 })

        Column({ space: 2 }) {
          Text(this.tr(this.title))
            .fontSize(TextStyles.body)
            .fontColor(C.text(this.isDark))
            .maxLines(1)
            .width('100%')
          if (this.subtitle.length > 0) {
            Text(this.tr(this.subtitle))
              .fontSize(TextStyles.caption)
              .fontColor(C.text3(this.isDark))
              .maxLines(2)
              .lineHeight(17)
              .width('100%')
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.isOn })
          .selectedColor(C.ink(this.isDark))
          .switchPointColor(C.inkFg(this.isDark))
          .width(44)
          .height(26)
          .onChange((value: boolean) => this.onToggle(value))
      }
      .width('100%')
      .constraintSize({
        minHeight: this.subtitle.length > 0
          ? (Layout.isDesktopForm() ? 62 : 68)
          : (Layout.isDesktopForm() ? 48 : 54)
      })
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })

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

/** Settings row: icon, title, value and a chevron. */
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
      Row({ space: 14 }) {
        AppIcon({
          name: this.icon,
          iconSize: 20,
          color: this.danger ? C.red : C.text2(this.isDark),
          strokeWidth: 1.7
        })

        Text(this.tr(this.title))
          .fontSize(TextStyles.body)
          .fontColor(this.danger ? C.red : C.text(this.isDark))
          .flexShrink(0)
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

        if (!this.danger && this.showChevron) {
          AppIcon({ name: 'chevronRight', iconSize: 16, color: C.text4(this.isDark), strokeWidth: 1.8 })
        }
      }
      .width('100%')
      .height(Layout.isDesktopForm() ? 48 : 54)
      .padding({ left: 16, right: 14 })
      .hoverEffect(HoverEffect.Highlight)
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
        AppIcon({ name: this.icon, iconSize: 20, color: C.text2(this.isDark), strokeWidth: 1.7 })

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
        .selectedColor(C.ink(this.isDark))
        .blockColor(C.ink(this.isDark))
        .trackColor(C.fillStrong(this.isDark))
        .onChange((next: number) => this.onValue(next))
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 10 })
  }
}
