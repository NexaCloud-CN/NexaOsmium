import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';
import { Device } from '../models/Models';
import { DeviceIdentity } from '../services/DeviceIdentity';
import { EmptyState, IconButton, PageHeader } from '../components/Basics';

/**
 * Devices tab, laid out like the Android client: a wide app bar with the
 * account avatar, a quiet sort/filter line, collapsible host sections and
 * large cover cards for each machine.
 */
@Component
export struct DevicesView {
  @Link isDark: boolean;
  @Link devices: Device[];
  @Prop vpWidth: number = 360;
  @Prop userName: string = '访客';
  @Prop avatarText: string = 'O';
  @Prop loading: boolean = false;
  @Prop error: string = '';
  onConnect: (device: Device) => void = () => {
  };
  onMore: (device: Device) => void = () => {
  };
  onAdd: () => void = () => {
  };
  onScan: () => void = () => {
  };
  onHistory: () => void = () => {
  };
  onRefresh: () => void = () => {
  };
  onLogin: () => void = () => {
  };
  onAccount: () => void = () => {
  };

  @State query: string = '';
  @State filter: number = 0;
  @State searchOpen: boolean = false;
  @State onlineFirst: boolean = true;
  @State computersOpen: boolean = true;
  @State mobilesOpen: boolean = true;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  private osLabel(device: Device): string {
    const os = device.osVersion;
    if (!device.isOnline) {
      return this.tr('离线');
    }
    if (os.length === 0) {
      return this.tr('在线');
    }
    return os;
  }

  private filtered(): Device[] {
    const result: Device[] = [];
    const q = this.query.trim().toLowerCase();
    for (let i = 0; i < this.devices.length; i++) {
      const device = this.devices[i];
      if (this.filter === 1 && !device.isOnline) {
        continue;
      }
      if (this.filter === 2 && device.isOnline) {
        continue;
      }
      if (q.length > 0) {
        const name = device.displayName().toLowerCase();
        const id = device.deviceId.toLowerCase();
        if (name.indexOf(q) < 0 && id.indexOf(q) < 0) {
          continue;
        }
      }
      result.push(device);
    }
    if (this.onlineFirst) {
      result.sort((a: Device, b: Device): number => {
        if (a.isOnline === b.isOnline) {
          return a.displayName().localeCompare(b.displayName());
        }
        return a.isOnline ? -1 : 1;
      });
    }
    return result;
  }

  private computers(): Device[] {
    const result: Device[] = [];
    const list = this.filtered();
    for (let i = 0; i < list.length; i++) {
      if (list[i].isComputer()) {
        result.push(list[i]);
      }
    }
    return result;
  }

  private mobiles(): Device[] {
    const result: Device[] = [];
    const list = this.filtered();
    for (let i = 0; i < list.length; i++) {
      if (!list[i].isComputer()) {
        result.push(list[i]);
      }
    }
    return result;
  }

  private filterLabel(): string {
    if (this.filter === 1) {
      return this.tr('在线设备');
    }
    if (this.filter === 2) {
      return this.tr('离线设备');
    }
    return this.tr('全部设备');
  }

  private cardHeight(): number {
    const width = Math.min(this.vpWidth - C.pagePadding * 2, Layout.contentMax(this.vpWidth));
    const height = width * 0.42;
    if (height < 150) {
      return 150;
    }
    if (height > 250) {
      return 250;
    }
    return height;
  }

  @Builder
  headerActions() {
    Row({ space: 2 }) {
      IconButton({
        icon: 'grid',
        buttonSize: 38,
        iconSize: 21,
        fg: C.text2(this.isDark),
        bg: Color.Transparent,
        onTap: () => {
          this.onlineFirst = !this.onlineFirst;
        }
      })
      IconButton({
        icon: 'plus',
        buttonSize: 38,
        iconSize: 22,
        fg: C.text(this.isDark),
        bg: Color.Transparent,
        onTap: () => this.onAdd()
      })
      IconButton({
        icon: 'search',
        buttonSize: 38,
        iconSize: 21,
        fg: this.searchOpen ? C.text(this.isDark) : C.text2(this.isDark),
        bg: Color.Transparent,
        onTap: () => {
          this.searchOpen = !this.searchOpen;
          if (!this.searchOpen) {
            this.query = '';
          }
        }
      })
    }
    .margin({ right: 0 })
  }

  /** Classifies a host by its reported OS so every platform gets its own mark. */
  private platform(device: Device): string {
    const os = device.osVersion.toLowerCase();
    if (os.indexOf('windows') >= 0 || os.indexOf('microsoft') >= 0) {
      return 'windows';
    }
    if (os.indexOf('mac') >= 0 || os.indexOf('os x') >= 0) {
      return 'macos';
    }
    if (os.indexOf('linux') >= 0 || os.indexOf('ubuntu') >= 0 || os.indexOf('debian') >= 0 ||
      os.indexOf('fedora') >= 0 || os.indexOf('arch') >= 0) {
      return 'linux';
    }
    if (os.indexOf('android') >= 0) {
      return 'android';
    }
    if (os.indexOf('ios') >= 0 || os.indexOf('iphone') >= 0 || os.indexOf('ipad') >= 0) {
      return 'ios';
    }
    if (os.indexOf('harmony') >= 0 || os.indexOf('openharmony') >= 0) {
      return 'harmony';
    }
    return 'other';
  }

  private platformLabel(device: Device): string {
    const kind = this.platform(device);
    if (kind === 'windows') {
      return 'Windows';
    }
    if (kind === 'macos') {
      return 'macOS';
    }
    if (kind === 'linux') {
      return 'Linux';
    }
    if (kind === 'android') {
      return 'Android';
    }
    if (kind === 'ios') {
      return 'iOS';
    }
    if (kind === 'harmony') {
      return 'HarmonyOS';
    }
    return this.tr('桌面设备');
  }

  private platformIcon(device: Device): string {
    const kind = this.platform(device);
    if (kind === 'macos') {
      return 'laptop';
    }
    if (kind === 'linux') {
      return 'terminal';
    }
    if (kind === 'android' || kind === 'ios') {
      return 'phone';
    }
    if (kind === 'harmony') {
      return 'tablet';
    }
    return 'monitor';
  }

  /** A four-pane Windows mark, drawn with native shapes so it stays crisp. */
  @Builder
  windowsMark(size: number, color: ResourceColor) {
    Column({ space: size * 0.1 }) {
      Row({ space: size * 0.1 }) {
        Column()
          .width(size * 0.45)
          .height(size * 0.45)
          .borderRadius(size * 0.04)
          .backgroundColor(color)
        Column()
          .width(size * 0.45)
          .height(size * 0.45)
          .borderRadius(size * 0.04)
          .backgroundColor(color)
      }

      Row({ space: size * 0.1 }) {
        Column()
          .width(size * 0.45)
          .height(size * 0.45)
          .borderRadius(size * 0.04)
          .backgroundColor(color)
        Column()
          .width(size * 0.45)
          .height(size * 0.45)
          .borderRadius(size * 0.04)
          .backgroundColor(color)
      }
    }
    .width(size)
    .height(size)
  }

  @Builder
  platformGlyph(device: Device, size: number, color: ResourceColor) {
    if (this.platform(device) === 'windows') {
      this.windowsMark(size * 0.62, color)
    } else {
      AppIcon({ name: this.platformIcon(device), iconSize: size * 0.68, color: color, strokeWidth: 1.7 })
    }
  }

  @Builder
  platformBadge(device: Device) {
    Stack() {
      this.platformGlyph(device, 54, device.isOnline ? '#F7F3EA' : '#8C8578')
    }
    .width(52)
    .height(52)
    .borderRadius(8)
    .backgroundColor(device.isOnline ? '#1FF1EEE6' : '#0FF1EEE6')
    .border({ width: 0.5, color: device.isOnline ? '#38F1EEE6' : '#1AF1EEE6' })
  }

  @Builder
  platformChip(device: Device) {
    Row({ space: 6 }) {
      this.platformGlyph(device, 14, device.isOnline ? '#EFECE4' : '#8C887E')
      Text(this.platformLabel(device))
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor(device.isOnline ? '#EFECE4' : '#8C887E')
        .letterSpacing(0.3)
    }
    .padding({ left: 8, right: 9, top: 4, bottom: 4 })
    .borderRadius(4)
    .backgroundColor('#33000000')
    .border({ width: 0.5, color: '#26F1EEE6' })
  }

  private coverStops(device: Device): Array<[ResourceColor, number]> {
    if (!device.isOnline) {
      return [['#2B2A27', 0.0], ['#191817', 1.0]];
    }
    return [['#242422', 0.0], ['#131312', 1.0]];
  }

  /** Platform cover: subtle tinted gradient, chip and crisp badge. */
  @Builder
  cardArt(device: Device) {
    Stack({ alignContent: Alignment.BottomStart }) {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 155,
          colors: this.coverStops(device)
        })

      // Platform chrome sits on top: a small chip on the left and a badge on
      // the right, so Windows, macOS, Linux and mobile hosts stay distinct.
      Column() {
        Row() {
          this.platformChip(device)
          Blank()
          this.platformBadge(device)
        }
        .width('100%')

        Blank()
      }
      .width('100%')
      .height('100%')
      .padding({ left: 14, right: 14, top: 12, bottom: 0 })

      Column()
        .width('100%')
        .height('62%')
        .linearGradient({
          angle: 180,
          colors: [['#00141210', 0.0], ['#66141210', 0.55], ['#E6141210', 1.0]]
        })

      Row() {
        Column({ space: 3 }) {
          Text(device.displayName())
            .fontSize(this.vpWidth >= 900 ? 21 : 19)
            .fontWeight(FontWeight.Bold)
            .fontColor(device.isOnline ? '#F7F3EA' : '#C9C5BB')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Row({ space: 6 }) {
            Text(DeviceIdentity.format(device.deviceId))
              .fontSize(TextStyles.body2)
              .fontColor(device.isOnline ? '#D9F4F1E8' : '#8C8578')

            Text('·')
              .fontSize(TextStyles.body2)
              .fontColor(device.isOnline ? '#80F4F1E8' : '#59554C')

            Text(this.osLabel(device))
              .fontSize(TextStyles.body2)
              .fontColor(device.isOnline ? '#D9F4F1E8' : '#8C8578')
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
          }
          .width('100%')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Stack() {
          AppIcon({ name: 'more', iconSize: 19, color: '#F1EEE6', strokeWidth: 1.9 })
        }
        .width(36)
        .height(36)
        .borderRadius(8)
        .backgroundColor('#26000000')
        .border({ width: 0.5, color: '#26F1EEE6' })
        .hitTestBehavior(HitTestMode.Block)
        .onClick(() => this.onMore(device))
      }
      .width('100%')
      .padding({ left: 16, right: 10, bottom: 12 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  deviceCard(device: Device) {
    Stack() {
      this.cardArt(device)
    }
    .width('100%')
    .height(this.cardHeight())
    .borderRadius(C.radius)
    .clip(true)
    .margin({ bottom: 12 })
    .onClick(() => this.onConnect(device))
    .gesture(LongPressGesture({ repeat: false }).onAction(() => this.onMore(device)))
  }

  @Builder
  sectionBar(title: string, open: boolean, toggle: () => void) {
    Row({ space: 10 }) {
      Text(this.tr(title))
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor(C.text3(this.isDark))
        .letterSpacing(1.1)
      Row()
        .height(0.5)
        .layoutWeight(1)
        .backgroundColor(C.line(this.isDark))
      Stack() {
        AppIcon({
          name: open ? 'chevronDown' : 'chevronUp',
          iconSize: 16,
          color: C.text3(this.isDark),
          strokeWidth: 1.9
        })
      }
      .width(28)
      .height(28)
      .onClick(toggle)
    }
    .width('100%')
    .height(32)
    .margin({ top: 12, bottom: 10 })
  }

  build() {
    Column() {
      PageHeader({
        title: '设备',
        isDark: this.isDark,
        vpWidth: this.vpWidth,
        topInset: Layout.topInset(this.vpWidth),
        showAvatar: true,
        trailing: (): void => {
          this.headerActions()
        },
        onAvatar: () => this.onAccount()
      })

      if (this.searchOpen) {
        Row({ space: 8 }) {
          AppIcon({ name: 'search', iconSize: 17, color: C.text3(this.isDark), strokeWidth: 1.9 })
          TextInput({ placeholder: this.tr('搜索设备名称或设备码'), text: this.query })
            .placeholderColor(C.text3(this.isDark))
            .fontColor(C.text(this.isDark))
            .fontSize(TextStyles.body2)
            .backgroundColor(Color.Transparent)
            .padding(0)
            .height(44)
            .layoutWeight(1)
            .defaultFocus(true)
            .onChange((value: string) => {
              this.query = value;
            })
          if (this.query.length > 0) {
            Stack() {
              AppIcon({ name: 'x', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 2 })
            }
            .width(20)
            .height(20)
            .borderRadius(10)
            .backgroundColor(C.fillStrong(this.isDark))
            .onClick(() => {
              this.query = '';
            })
          }
        }
        .width('100%')
        .height(44)
        .padding({ left: 14, right: 12 })
        .borderRadius(8)
        .backgroundColor(C.fill(this.isDark))
        .border({ width: 0.6, color: C.line(this.isDark) })
        .margin({ left: C.pagePadding, right: C.pagePadding, top: 10 })
      }

      Scroll() {
        Row() {
          Column() {
            // ---- Sort / filter line -----------------------------------------
            Row() {
              Row({ space: 5 }) {
                Text(this.filterLabel())
                  .fontSize(TextStyles.body2)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C.text(this.isDark))
                Text('·')
                  .fontSize(TextStyles.body2)
                  .fontColor(C.text3(this.isDark))
                Text(this.tr(this.onlineFirst ? '在线优先' : '名称排序'))
                  .fontSize(TextStyles.body2)
                  .fontColor(C.text2(this.isDark))
                AppIcon({ name: 'chevronDown', iconSize: 13, color: C.text3(this.isDark), strokeWidth: 2 })
              }
              .height(46)
              .layoutWeight(1)
              .onClick(() => {
                this.filter = (this.filter + 1) % 3;
              })

              Stack() {
                AppIcon({ name: 'menu', iconSize: 21, color: C.text2(this.isDark), strokeWidth: 1.9 })
              }
              .width(38)
              .height(38)
              .onClick(() => {
                this.onlineFirst = !this.onlineFirst;
              })
            }
            .width('100%')
            .padding({ right: 2 })

            if (this.error.length > 0 && this.devices.length > 0) {
              Row({ space: 8 }) {
                AppIcon({ name: 'alert', iconSize: 15, color: C.text2(this.isDark), strokeWidth: 1.9 })
                Text(this.tr(this.error))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.text2(this.isDark))
                  .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 9, bottom: 9 })
              .borderRadius(8)
              .backgroundColor(C.fill(this.isDark))
              .border({ width: 0.6, color: C.line(this.isDark) })
              .margin({ top: 4, bottom: 6 })
            }

            if (this.loading && this.devices.length === 0) {
              Column({ space: 10 }) {
                LoadingProgress()
                  .width(26)
                  .height(26)
                  .color(C.text2(this.isDark))
                Text(this.tr('正在同步设备'))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.text3(this.isDark))
              }
              .width('100%')
              .padding({ top: 60, bottom: 60 })
            } else if (this.devices.length === 0 && this.error.length > 0) {
              EmptyState({
                icon: 'alert',
                title: '设备加载失败',
                subtitle: this.error,
                action: '重新加载',
                isDark: this.isDark,
                onAction: () => this.onRefresh()
              })
            } else if (this.filtered().length === 0) {
              EmptyState({
                icon: 'devices',
                title: this.devices.length === 0 ? '还没有绑定设备' : '没有匹配的设备',
                subtitle: this.devices.length === 0
                  ? '在电脑上安装 NexaOsmium 主机端，然后使用设备码或扫码完成绑定。'
                  : '试试其他关键词或筛选条件。',
                action: this.devices.length === 0 ? '添加第一台设备' : '清除筛选',
                isDark: this.isDark,
                onAction: () => {
                  if (this.devices.length === 0) {
                    this.onAdd();
                  } else {
                    this.query = '';
                    this.filter = 0;
                  }
                }
              })
            } else {
              if (this.computers().length > 0) {
                this.sectionBar('电脑连接', this.computersOpen, () => {
                  this.computersOpen = !this.computersOpen;
                })
                if (this.computersOpen) {
                  ForEach(this.computers(), (device: Device) => {
                    this.deviceCard(device)
                  }, (device: Device) => device.deviceId + '|' + device.displayName() + '|' +
                    device.isOnline + '|' + device.isBeingControlled)
                }
              }

              if (this.mobiles().length > 0) {
                this.sectionBar('移动设备', this.mobilesOpen, () => {
                  this.mobilesOpen = !this.mobilesOpen;
                })
                if (this.mobilesOpen) {
                  ForEach(this.mobiles(), (device: Device) => {
                    this.deviceCard(device)
                  }, (device: Device) => device.deviceId + '|' + device.displayName() + '|' +
                    device.isOnline + '|' + device.isBeingControlled)
                }
              }
            }

            Column()
              .width('100%')
              .height(124)
          }
          .width('100%')
          .constraintSize({ maxWidth: Layout.contentMax(this.vpWidth) })
          .padding({ left: C.pagePadding, right: C.pagePadding, top: 6 })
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
  }
}
