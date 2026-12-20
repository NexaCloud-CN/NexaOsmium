import { C } from '../common/Theme';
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
 * Flat bottom tab bar.
 *
 * Sits in normal flow at the bottom of the shell, reserves the system gesture
 * inset below its items, and separates itself from content with a hairline.
 * The active tab is marked by weight and a short ink rule beneath its label.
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

  private activeColor(): string {
    return C.text(this.isDark);
  }

  private idle(): string {
    return C.text3(this.isDark);
  }

  @Builder
  dockItem(entry: DockEntry, index: number) {
    Column({ space: 3 }) {
      AppIcon({
        name: entry.icon,
        iconSize: 21,
        color: this.active === index ? this.activeColor() : this.idle(),
        strokeWidth: this.active === index ? 2.1 : 1.7
      })

      Text(this.tr(entry.label))
        .fontSize(10.5)
        .fontWeight(this.active === index ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.active === index ? this.activeColor() : this.idle())
        .maxLines(1)

      Row()
        .width(this.active === index ? 12 : 0)
        .height(2)
        .borderRadius(1)
        .backgroundColor(C.text(this.isDark))
    }
    .layoutWeight(1)
    .height(54)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      if (index !== this.active) {
        this.onSelect(index);
      }
    })
  }

  build() {
    Column() {
      Divider()
        .strokeWidth(0.5)
        .color(C.line(this.isDark))

      Row() {
        this.dockItem(this.entries[0], 0)
        this.dockItem(this.entries[1], 1)
        this.dockItem(this.entries[2], 2)
        this.dockItem(this.entries[3], 3)
      }
      .width('100%')
      .constraintSize({ maxWidth: 520 })
      .height(54)
      .padding({ left: 4, right: 4 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding({ bottom: this.bottomInset })
    .backgroundColor(C.bar(this.isDark))
  }
}
