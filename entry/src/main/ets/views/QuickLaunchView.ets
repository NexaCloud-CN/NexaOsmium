import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';
import { Device, QuickApp } from '../models/Models';
import { DeviceIdentity } from '../services/DeviceIdentity';
import { EmptyState, IconButton, PageHeader } from '../components/Basics';

/**
 * Quick launch: apps published by signed-in hosts, shown as a compact grid
 * with search and category filters.
 */
@Component
export struct QuickLaunchView {
  @Link isDark: boolean;
  @Link apps: QuickApp[];
  @Prop userId: string = '';
  @Link devices: Device[];
  @Prop vpWidth: number = 360;
  @Prop loading: boolean = false;
  @Prop error: string = '';
  onLaunch: (app: QuickApp) => void = () => {
  };
  onRefresh: () => void = () => {
  };

  @State category: string = '全部';
  @State query: string = '';
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  private categories: string[] = ['全部', '办公', '游戏', '设计', '娱乐', '工具'];

  private canLaunch(app: QuickApp): boolean {
    return QuickApp.canLaunch(app, DeviceIdentity.findDevice(this.devices, app.deviceId), this.userId);
  }

  private filtered(): QuickApp[] {
    const result: QuickApp[] = [];
    const q = this.query.trim().toLowerCase();
    for (let i = 0; i < this.apps.length; i++) {
      const app = this.apps[i];
      if (this.category !== '全部' && app.category !== this.category) {
        continue;
      }
      if (q.length > 0) {
        const name = app.name.toLowerCase();
        const device = app.deviceName.toLowerCase();
        if (name.indexOf(q) < 0 && device.indexOf(q) < 0) {
          continue;
        }
      }
      result.push(app);
    }
    return result;
  }

  private tileWidth(): string {
    const threshold = Layout.isDesktopForm() ? 1280 : 900;
    if (this.vpWidth >= threshold + 260) {
      return '24%';
    }
    if (this.vpWidth >= threshold) {
      return '32.4%';
    }
    if (this.vpWidth >= 600) {
      return '49%';
    }
    return '100%';
  }

  @Builder
  categoryChip(item: string) {
    Column({ space: 5 }) {
      Text(this.tr(item))
        .fontSize(TextStyles.body2)
        .fontWeight(this.category === item ? FontWeight.Medium : FontWeight.Normal)
        .fontColor(this.category === item ? C.text(this.isDark) : C.text2(this.isDark))
        .height(24)
      Row()
        .width('100%')
        .height(2)
        .borderRadius(1)
        .backgroundColor(this.category === item ? C.ink(this.isDark) : Color.Transparent)
    }
    .height(34)
    .padding({ left: 8, right: 8 })
    .hoverEffect(HoverEffect.Highlight)
    .animation({ duration: 160, curve: Curve.EaseOut })
    .onClick(() => {
      this.category = item;
    })
  }

  @Builder
  appTile(app: QuickApp) {
    Row({ space: 12 }) {
      Stack() {
        AppIcon({
          name: app.icon.length > 0 ? app.icon : 'grid',
          iconSize: 17,
          color: this.canLaunch(app) ? C.text2(this.isDark) : C.text4(this.isDark),
          strokeWidth: 1.7
        })
      }
      .width(32)
      .height(32)
      .borderRadius(C.radiusSmall)
      .backgroundColor(C.fill(this.isDark))

      Column({ space: 3 }) {
        Text(app.name)
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.canLaunch(app) ? C.text(this.isDark) : C.text3(this.isDark))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(app.deviceName)
          .fontSize(TextStyles.caption)
          .fontColor(C.text3(this.isDark))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.canLaunch(app)) {
        AppIcon({ name: 'play', iconSize: 15, color: C.brandInk(this.isDark), strokeWidth: 1.8 })
      } else {
        Text(this.tr('离线'))
          .fontSize(TextStyles.tiny)
          .fontColor(C.text3(this.isDark))
      }
    }
    .width(this.tileWidth())
    .height(58)
    .padding({ left: 12, right: 12 })
    .margin({ bottom: 10 })
    .borderRadius(Layout.cardRadius())
    .backgroundColor(C.card(this.isDark))
    .border({ width: 0.8, color: C.line(this.isDark) })
    .hoverEffect(HoverEffect.Highlight)
    .onClick(() => {
      if (this.canLaunch(app)) {
        this.onLaunch(app);
      }
    })
  }

  build() {
    Column() {
      PageHeader({
        title: '快速启动',
        isDark: this.isDark,
        vpWidth: this.vpWidth,
        topInset: Layout.topInset(this.vpWidth),
        trailing: (): void => {
          IconButton({
            icon: 'refresh',
            buttonSize: 36,
            iconSize: 19,
            fg: C.text2(this.isDark),
            onTap: () => this.onRefresh()
          })
        }
      })

      Scroll() {
        Row() {
          Column() {
            if (this.error.length > 0 && this.apps.length > 0) {
              Row({ space: 8 }) {
                AppIcon({ name: 'alert', iconSize: 14, color: C.text2(this.isDark), strokeWidth: 1.8 })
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

            if (this.loading && this.apps.length === 0) {
              Column({ space: 10 }) {
                LoadingProgress()
                  .width(24)
                  .height(24)
                  .color(C.text3(this.isDark))
                Text(this.tr('正在同步快捷启动'))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.text3(this.isDark))
              }
              .width('100%')
              .padding({ top: 64, bottom: 64 })
            } else if (this.apps.length === 0 && this.error.length > 0) {
              EmptyState({
                icon: 'alert',
                title: '快捷启动加载失败',
                subtitle: this.error,
                isDark: this.isDark,
                action: '重新加载',
                onAction: () => this.onRefresh()
              })
            } else if (this.apps.length === 0) {
              EmptyState({
                icon: 'grid',
                title: '暂无快速启动程序',
                subtitle: '在电脑端添加程序后，会自动显示在这里。',
                isDark: this.isDark,
                action: '刷新列表',
                onAction: () => this.onRefresh()
              })
            } else {
              // ---- Search and filters --------------------------------------
              Row({ space: 8 }) {
                Row({ space: 8 }) {
                  AppIcon({ name: 'search', iconSize: 16, color: C.text3(this.isDark), strokeWidth: 1.8 })
                  TextInput({ placeholder: this.tr('搜索应用或设备'), text: this.query })
                    .placeholderColor(C.text3(this.isDark))
                    .fontColor(C.text(this.isDark))
                    .fontSize(TextStyles.body2)
                    .backgroundColor(Color.Transparent)
                    .padding(0)
                    .height(40)
                    .layoutWeight(1)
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
                .layoutWeight(1)
              }
              .width('100%')
              .margin({ top: 2 })

              Scroll() {
                Row({ space: 2 }) {
                  ForEach(this.categories, (item: string) => {
                    this.categoryChip(item)
                  }, (item: string) => item)
                }
              }
              .width('100%')
              .scrollable(ScrollDirection.Horizontal)
              .scrollBar(BarState.Off)
              .edgeEffect(EdgeEffect.Spring)
              .margin({ top: 10 })

              if (this.filtered().length === 0) {
                EmptyState({
                  icon: 'search',
                  title: '没有匹配的应用',
                  subtitle: '试试其他关键词或分类。',
                  isDark: this.isDark
                })
                .margin({ top: 16 })
              } else {
                Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
                  ForEach(this.filtered(), (app: QuickApp) => {
                    this.appTile(app)
                  }, (app: QuickApp) => app.id + '|' + app.name + '|' + app.online + '|' + app.deviceName + '|' + this.category)
                }
                .width('100%')
                .margin({ top: 14 })
              }
            }

            Column()
              .width('100%')
              .height(Layout.isDesktopForm() ? 48 : 24)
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
