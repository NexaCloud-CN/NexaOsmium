import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { T } from '../common/I18n';

class DockEntry {
  label: string = '';
  icon: string = '';

  constructor(label: string, icon: string) {
    this.label = label;
    this.icon = icon;
  }
}

/**
 * Mobile bottom navigation.
 *
 * A full-width translucent bar with a blurred backdrop, floating above the
 * content. The active tab gets a soft capsule behind its icon so the location
 * stays obvious under one-handed use without heavy chrome.
 */
@Component
export struct BottomDock {
  @Prop active: number = 0;
  @Prop isDark: boolean = false;
  @Prop vpWidth: number = 360;
  @Prop bottomInset: number = 0;
  @StorageLink('lang') lang: string = 'zh-Hans';
  onSelect: (index: number) => void = () => {
  };

  private entries: DockEntry[] = [
    new DockEntry('设备', 'devices'),
    new DockEntry('快启', 'grid'),
    new DockEntry('连接', 'bolt'),
    new DockEntry('我的', 'user')
  ];

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  @Builder
  dockItem(entry: DockEntry, index: number) {
    Column({ space: 2 }) {
      Stack() {
        Row()
          .width(46)
          .height(28)
          .borderRadius(14)
          .backgroundColor(this.active === index ? C.inkSoft(this.isDark) : Color.Transparent)
          .opacity(this.active === index ? 1 : 0)

        AppIcon({
          name: entry.icon,
          iconSize: 21,
          color: this.active === index ? C.brandInk(this.isDark) : C.text3(this.isDark),
          strokeWidth: this.active === index ? 2 : 1.6
        })
      }
      .width(46)
      .height(28)

      Text(this.tr(entry.label))
        .fontSize(TextStyles.tiny)
        .fontWeight(this.active === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.active === index ? C.text(this.isDark) : C.text3(this.isDark))
        .maxLines(1)
    }
    .layoutWeight(1)
    .height(56)
    .justifyContent(FlexAlign.Center)
    .animation({ duration: 180, curve: Curve.EaseOut })
    .hoverEffect(HoverEffect.Highlight)
    .onClick(() => {
      if (index !== this.active) {
        this.onSelect(index);
      }
    })
  }

  build() {
    Column() {
      Row() {
        this.dockItem(this.entries[0], 0)
        this.dockItem(this.entries[1], 1)
        this.dockItem(this.entries[2], 2)
        this.dockItem(this.entries[3], 3)
      }
      .width('100%')
      .constraintSize({ maxWidth: 560 })
      .height(56)
      .padding({ left: 6, right: 6 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 3, bottom: this.bottomInset })
    .backgroundColor(this.isDark ? '#CC1C1C1C' : '#CCF5F5F5')
    .backgroundBlurStyle(BlurStyle.COMPONENT_THICK)
    .border({ width: { top: 0.5 }, color: C.line(this.isDark) })
  }
}
