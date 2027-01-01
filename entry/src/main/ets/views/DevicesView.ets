import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';
import { Device } from '../models/Models';
import { DeviceIdentity } from '../services/DeviceIdentity';
import { EmptyState, IconButton, PageHeader } from '../components/Basics';

/**
 * Devices: a calm card grid of bound hosts. Desktop lays cards out in one to
 * three columns depending on the content width; phones keep a single column.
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
      this.windowsMark(size * 0.72, color)
    } else {
      AppIcon({ name: this.platformIcon(device), iconSize: size, color: color, strokeWidth: 1.7 })
    }
  }

  @Builder
  headerActions() {
    Row({ space: 4 }) {
      if (!Layout.isDesktopForm()) {
        IconButton({
          icon: 'search',
          fg: this.searchOpen ? C.brandInk(this.isDark) : C.text2(this.isDark),
          onTap: () => {
            this.searchOpen = !this.searchOpen;
            if (!this.searchOpen) {
              this.query = '';
            }
          }
        })
      }

      if (Layout.isDesktopForm()) {
        Row({ space: 6 }) {
          AppIcon({ name: 'plus', iconSize: 15, color: C.inkFg(this.isDark), strokeWidth: 2 })
          Text(this.tr('添加设备'))
            .fontSize(TextStyles.body2)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.inkFg(this.isDark))
        }
        .height(32)
        .padding({ left: 11, right: 12 })
        .borderRadius(C.radiusSmall)
        .backgroundColor(C.ink(this.isDark))
        .hoverEffect(HoverEffect.Highlight)
        .onClick(() => this.onAdd())
      } else {
        IconButton({
          icon: 'plus',
          fg: C.text(this.isDark),
          onTap: () => this.onAdd()
        })
      }
    }
  }

  @Builder
  searchField(widthValue: number) {
    Row({ space: 8 }) {
      AppIcon({ name: 'search', iconSize: 15, color: C.text3(this.isDark), strokeWidth: 1.7 })
      TextInput({ placeholder: this.tr('搜索设备名称或设备码'), text: this.query })
        .placeholderColor(C.text3(this.isDark))
        .fontColor(C.text(this.isDark))
        .fontSize(TextStyles.body2)
        .backgroundColor(Color.Transparent)
        .padding(0)
        .height(30)
        .layoutWeight(1)
        .onChange((value: string) => {
          this.query = value;
        })
      if (this.query.length > 0) {
        Stack() {
          AppIcon({ name: 'x', iconSize: 10, color: C.text3(this.isDark), strokeWidth: 2 })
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
    .width(widthValue)
    .height(32)
    .padding({ left: 10, right: 6 })
    .borderRadius(C.radiusSmall)
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.8, color: C.lineStrong(this.isDark) })
  }

  /** WinUI-style underline tab. */
  @Builder
  filterTab(label: string, value: number) {
    Column({ space: 5 }) {
      Text(this.tr(label))
        .fontSize(TextStyles.body2)
        .fontWeight(this.filter === value ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.filter === value ? C.text(this.isDark) : C.text2(this.isDark))
        .height(24)
      Row()
        .width('100%')
        .height(2)
        .borderRadius(1)
        .backgroundColor(this.filter === value ? C.ink(this.isDark) : Color.Transparent)
    }
    .height(34)
    .padding({ left: 8, right: 8 })
    .margin({ right: 2 })
    .hoverEffect(HoverEffect.Highlight)
    .animation({ duration: 160, curve: Curve.EaseOut })
    .onClick(() => {
      this.filter = value;
    })
  }

  @Builder
  deviceCard(device: Device) {
    Column() {
      Row({ space: 12 }) {
        Stack() {
          this.platformGlyph(device, 22, device.isOnline ? C.text(this.isDark) : C.text3(this.isDark))
        }
        .width(44)
        .height(44)
        .borderRadius(10)
        .backgroundColor(C.fill(this.isDark))

        Column({ space: 3 }) {
          Text(device.displayName())
            .fontSize(TextStyles.body)
            .fontWeight(FontWeight.Medium)
            .fontColor(C.text(this.isDark))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')

          Row({ space: 6 }) {
            Circle()
              .width(6)
              .height(6)
              .fill(device.isOnline ? C.green : C.text4(this.isDark))
            Text(device.isOnline ? this.tr('在线') : this.tr('离线'))
              .fontSize(TextStyles.caption)
              .fontColor(device.isOnline ? C.text2(this.isDark) : C.text3(this.isDark))
            Text('·')
              .fontSize(TextStyles.caption)
              .fontColor(C.text4(this.isDark))
            Text(this.platformLabel(device))
              .fontSize(TextStyles.caption)
              .fontColor(C.text3(this.isDark))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Stack() {
          AppIcon({ name: 'more', iconSize: 17, color: C.text3(this.isDark), strokeWidth: 1.8 })
        }
        .width(32)
        .height(32)
        .borderRadius(C.radiusSmall)
        .hoverEffect(HoverEffect.Highlight)
        .onClick(() => this.onMore(device))
      }
      .width('100%')

      Row({ space: 8 }) {
        Text(DeviceIdentity.format(device.deviceId))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))

        if (device.isBeingControlled) {
          Text(this.tr('正在被控制'))
            .fontSize(10)
            .fontColor(C.brandInk(this.isDark))
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
            .backgroundColor(C.inkSoft(this.isDark))
        }

        Blank()

        Text(this.tr('连接'))
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(device.isOnline ? C.brandInk(this.isDark) : C.text3(this.isDark))
          .padding({ left: 8, right: 2, top: 4, bottom: 4 })
      }
      .width('100%')
      .margin({ top: 16 })
    }
    .width(Layout.deviceCardWidth(this.vpWidth))
    .padding(16)
    .margin({ bottom: 12 })
    .borderRadius(Layout.isDesktopForm() ? C.radius : C.radiusLarge)
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.8, color: C.line(this.isDark) })
    .hoverEffect(HoverEffect.Highlight)
    .onClick(() => this.onConnect(device))
    .gesture(LongPressGesture({ repeat: false }).onAction(() => this.onMore(device)))
  }

  @Builder
  sectionBar(title: string, count: number, open: boolean, toggle: () => void) {
    Row({ space: 6 }) {
      Text(this.tr(title))
        .fontSize(TextStyles.body2)
        .fontWeight(FontWeight.Medium)
        .fontColor(C.text2(this.isDark))
      Text(count.toString())
        .fontSize(TextStyles.caption)
        .fontColor(C.text3(this.isDark))
      AppIcon({
        name: open ? 'chevronDown' : 'chevronRight',
        iconSize: 13,
        color: C.text3(this.isDark),
        strokeWidth: 1.9
      })
    }
    .height(32)
    .padding({ right: 8 })
    .margin({ top: 6, bottom: 8 })
    .onClick(toggle)
  }

  @Builder
  tableHead() {
    Row({ space: 12 }) {
      Text(this.tr('名称'))
        .fontSize(TextStyles.caption)
        .fontColor(C.text3(this.isDark))
        .layoutWeight(1)
      if (this.vpWidth >= 1000) {
        Text(this.tr('平台'))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
          .width(104)
      }
      Text(this.tr('状态'))
        .fontSize(TextStyles.caption)
        .fontColor(C.text3(this.isDark))
        .width(88)
      if (this.vpWidth >= 1000) {
        Text(this.tr('设备码'))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
          .width(132)
      }
      Row()
        .width(86)
    }
    .width('100%')
    .height(32)
    .padding({ left: 16, right: 10 })
    .backgroundColor(C.cardSoft(this.isDark))
    .border({ width: { bottom: 0.5 }, color: C.line(this.isDark) })
  }

  @Builder
  groupHeader(title: string, count: number) {
    Row({ space: 6 }) {
      Text(this.tr(title))
        .fontSize(TextStyles.caption)
        .fontWeight(FontWeight.Medium)
        .fontColor(C.text3(this.isDark))
      Text(count.toString())
        .fontSize(11)
        .fontColor(C.text4(this.isDark))
    }
    .width('100%')
    .height(30)
    .padding({ left: 16 })
    .backgroundColor(C.cardSoft(this.isDark))
    .border({ width: { bottom: 0.5 }, color: C.line(this.isDark) })
  }

  @Builder
  deviceRow(device: Device) {
    Row({ space: 12 }) {
      Row({ space: 12 }) {
        Stack() {
          this.platformGlyph(device, 17, device.isOnline ? C.text2(this.isDark) : C.text3(this.isDark))
        }
        .width(32)
        .height(32)
        .borderRadius(C.radiusSmall)
        .backgroundColor(C.fill(this.isDark))

        Text(device.displayName())
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(device.isOnline ? C.text(this.isDark) : C.text3(this.isDark))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        if (device.isBeingControlled) {
          Text(this.tr('正在被控制'))
            .fontSize(10)
            .fontColor(C.text2(this.isDark))
            .padding({ left: 5, right: 5, top: 1, bottom: 1 })
            .borderRadius(4)
            .backgroundColor(C.fill(this.isDark))
        }
      }
      .layoutWeight(1)

      if (this.vpWidth >= 1000) {
        Text(this.platformLabel(device))
          .fontSize(TextStyles.caption)
          .fontColor(C.text2(this.isDark))
          .width(104)
          .maxLines(1)
      }

      Row({ space: 6 }) {
        Circle()
          .width(6)
          .height(6)
          .fill(device.isOnline ? C.green : C.text4(this.isDark))
        Text(device.isOnline ? this.tr('在线') : this.tr('离线'))
          .fontSize(TextStyles.caption)
          .fontColor(device.isOnline ? C.text2(this.isDark) : C.text3(this.isDark))
      }
      .width(88)

      if (this.vpWidth >= 1000) {
        Text(DeviceIdentity.format(device.deviceId))
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
          .width(132)
      }

      Row({ space: 2 }) {
        Text(this.tr('连接'))
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(device.isOnline ? C.brandInk(this.isDark) : C.text3(this.isDark))
          .padding({ left: 6, right: 4, top: 4, bottom: 4 })
        Stack() {
          AppIcon({ name: 'more', iconSize: 16, color: C.text3(this.isDark), strokeWidth: 1.8 })
        }
        .width(28)
        .height(28)
        .borderRadius(C.radiusSmall)
        .hoverEffect(HoverEffect.Highlight)
        .onClick(() => this.onMore(device))
      }
      .width(86)
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .height(54)
    .padding({ left: 16, right: 10 })
    .border({ width: { bottom: 0.5 }, color: C.line(this.isDark) })
    .hoverEffect(HoverEffect.Highlight)
    .onClick(() => this.onConnect(device))
    .gesture(LongPressGesture({ repeat: false }).onAction(() => this.onMore(device)))
  }

  @Builder
  desktopTable() {
    Column() {
      this.tableHead()
      if (this.computers().length > 0) {
        this.groupHeader('电脑', this.computers().length)
        ForEach(this.computers(), (device: Device) => {
          this.deviceRow(device)
        }, (device: Device) => device.deviceId + '|' + device.displayName() + '|' +
          device.isOnline + '|' + device.isBeingControlled + '|' + device.osVersion)
      }
      if (this.mobiles().length > 0) {
        this.groupHeader('移动设备', this.mobiles().length)
        ForEach(this.mobiles(), (device: Device) => {
          this.deviceRow(device)
        }, (device: Device) => device.deviceId + '|' + device.displayName() + '|' +
          device.isOnline + '|' + device.isBeingControlled + '|' + device.osVersion)
      }
    }
    .width('100%')
    .borderRadius(C.radius)
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.8, color: C.line(this.isDark) })
    .clip(true)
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

      if (this.searchOpen && !Layout.isDesktopForm()) {
        Row() {
          Row({ space: 8 }) {
            AppIcon({ name: 'search', iconSize: 16, color: C.text3(this.isDark), strokeWidth: 1.8 })
            TextInput({ placeholder: this.tr('搜索设备名称或设备码'), text: this.query })
              .placeholderColor(C.text3(this.isDark))
              .fontColor(C.text(this.isDark))
              .fontSize(TextStyles.body2)
              .backgroundColor(Color.Transparent)
              .padding(0)
              .height(40)
              .layoutWeight(1)
              .defaultFocus(true)
              .onChange((value: string) => {
                this.query = value;
              })
            if (this.query.length > 0) {
              Stack() {
                AppIcon({ name: 'x', iconSize: 11, color: C.text3(this.isDark), strokeWidth: 2 })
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
          .height(40)
          .padding({ left: 12, right: 10 })
          .borderRadius(C.radiusSmall)
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.8, color: C.lineStrong(this.isDark) })
        }
        .width('100%')
        .constraintSize({ maxWidth: Layout.contentMax(this.vpWidth) })
        .padding({ left: Layout.pagePadding(), right: Layout.pagePadding(), top: 4 })
      }

      Scroll() {
        Row() {
          Column() {
            // ---- Search, filter and sort toolbar -----------------------------
            Row({ space: 6 }) {
              if (Layout.isDesktopForm()) {
                this.searchField(240)
              }

              this.filterTab('全部', 0)
              this.filterTab('在线', 1)
              this.filterTab('离线', 2)

              Blank()

              Row({ space: 4 }) {
                Text(this.tr(this.onlineFirst ? '在线优先' : '名称排序'))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.text2(this.isDark))
                AppIcon({ name: 'chevronDown', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 2 })
              }
              .height(32)
              .padding({ left: 8, right: 8 })
              .borderRadius(C.radiusSmall)
              .hoverEffect(HoverEffect.Highlight)
              .onClick(() => {
                this.onlineFirst = !this.onlineFirst;
              })
            }
            .width('100%')
            .margin({ top: 0, bottom: 10 })

            if (this.error.length > 0 && this.devices.length > 0) {
              Row({ space: 8 }) {
                AppIcon({ name: 'alert', iconSize: 15, color: C.text2(this.isDark), strokeWidth: 1.8 })
                Text(this.tr(this.error))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.text2(this.isDark))
                  .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 9, bottom: 9 })
              .borderRadius(C.radiusSmall)
              .backgroundColor(C.card(this.isDark))
              .border({ width: 0.8, color: C.line(this.isDark) })
              .margin({ bottom: 10 })
            }

            if (this.loading && this.devices.length === 0) {
              Column({ space: 10 }) {
                LoadingProgress()
                  .width(24)
                  .height(24)
                  .color(C.text3(this.isDark))
                Text(this.tr('正在同步设备'))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.text3(this.isDark))
              }
              .width('100%')
              .padding({ top: 64, bottom: 64 })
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
            } else if (Layout.isDesktopForm()) {
              this.desktopTable()
            } else {
              if (this.computers().length > 0) {
                this.sectionBar('电脑', this.computers().length, this.computersOpen, () => {
                  this.computersOpen = !this.computersOpen;
                })
                if (this.computersOpen) {
                  Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                    ForEach(this.computers(), (device: Device) => {
                      this.deviceCard(device)
                    }, (device: Device) => device.deviceId + '|' + device.displayName() + '|' +
                      device.isOnline + '|' + device.isBeingControlled + '|' + device.osVersion)
                  }
                  .width('100%')
                }
              }

              if (this.mobiles().length > 0) {
                this.sectionBar('移动设备', this.mobiles().length, this.mobilesOpen, () => {
                  this.mobilesOpen = !this.mobilesOpen;
                })
                if (this.mobilesOpen) {
                  Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                    ForEach(this.mobiles(), (device: Device) => {
                      this.deviceCard(device)
                    }, (device: Device) => device.deviceId + '|' + device.displayName() + '|' +
                      device.isOnline + '|' + device.isBeingControlled + '|' + device.osVersion)
                  }
                  .width('100%')
                }
              }
            }

            Column()
              .width('100%')
              .height(Layout.isDesktopForm() ? 40 : 24)
          }
          .width('100%')
          .constraintSize({ maxWidth: Layout.contentMax(this.vpWidth) })
          .padding({ left: Layout.pagePadding(), right: Layout.pagePadding(), top: 8 })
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
