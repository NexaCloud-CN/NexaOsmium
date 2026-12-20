import { common } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';
import { NavHeader, SectionHeader } from '../components/Basics';

@Entry
@Component
struct AboutPage {
  @StorageLink('isDark') isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  @State pageWidth: number = 360;

  private openUrl(url: string): void {
    const context = getContext(this) as common.UIAbilityContext;
    context.openLink(url).catch(() => {
      promptAction.showToast({ message: this.tr('无法打开链接') });
    });
  }

  @Builder
  versionRow(label: string, value: string, last: boolean) {
    Column() {
      Row() {
        Text(this.tr(label))
          .fontSize(TextStyles.body2)
          .fontColor(C.text(this.isDark))
          .layoutWeight(1)
        Text(value)
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text2(this.isDark))
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 13, bottom: 13 })

      if (!last) {
        Divider()
          .strokeWidth(0.5)
          .color(C.line(this.isDark))
          .margin({ left: 14, right: 14 })
      }
    }
    .width('100%')
  }

  @Builder
  linkRow(icon: string, title: string, subtitle: string, url: string, last: boolean) {
    Column() {
      Row({ space: 12 }) {
        Stack() {
          AppIcon({ name: icon, iconSize: 17, color: C.text2(this.isDark), strokeWidth: 1.8 })
        }
        .width(36)
        .height(36)
        .borderRadius(8)
        .backgroundColor(C.fill(this.isDark))

        Column({ space: 2 }) {
          Text(this.tr(title))
            .fontSize(TextStyles.body2)
            .fontColor(C.text(this.isDark))
          Text(subtitle)
            .fontSize(TextStyles.tiny)
            .fontColor(C.text3(this.isDark))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        AppIcon({ name: 'external', iconSize: 14, color: C.text4(this.isDark), strokeWidth: 2 })
      }
      .width('100%')
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .onClick(() => this.openUrl(url))

      if (!last) {
        Divider()
          .strokeWidth(0.5)
          .color(C.line(this.isDark))
          .margin({ left: 62, right: 12 })
      }
    }
    .width('100%')
  }

  @Builder
  logLine(index: string, text: string) {
    Row({ space: 10 }) {
      Stack() {
        Text(index)
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text3(this.isDark))
      }
      .width(20)
      .height(20)

      Text(this.tr(text))
        .fontSize(TextStyles.caption)
        .fontColor(C.text2(this.isDark))
        .lineHeight(20)
        .layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ left: 14, right: 14, top: 5, bottom: 5 })
  }

  build() {
    Column() {
      Row() {
        NavHeader({
          title: '关于',
          isDark: this.isDark,
          onBack: () => router.back()
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: Layout.topInset(this.pageWidth) })

      Scroll() {
        Row() {
          Column() {
            // ---- Brand hero ------------------------------------------------
            Column({ space: 10 }) {
              Image($r('app.media.nexa_logo'))
                .width(78)
                .height(78)
                .objectFit(ImageFit.Contain)
                .borderRadius(20)
              Text('NexaOsmium')
                .fontSize(25)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.text(this.isDark))
                .letterSpacing(0.3)

                Text('for HarmonyOS NEXT · v1.1.0')
                  .fontSize(TextStyles.tiny)
                  .fontColor(C.text3(this.isDark))

                Row({ space: 6 }) {
                  AppIcon({ name: 'sparkles', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 1.8 })
                  Text(this.tr('本项目为 SinoFlare NorthStar Initiative 扶持项目'))
                    .fontSize(11)
                    .fontColor(C.text2(this.isDark))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                .borderRadius(4)
                .backgroundColor(C.fill(this.isDark))
                .margin({ top: 2 })
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 26, bottom: 24 })
              .alignItems(HorizontalAlign.Center)
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.6, color: C.line(this.isDark) })
            .clip(true)

            Text(this.tr('NexaOsmium 是 Osmium 第三方社区项目，致力于打造最好用的 HarmonyOS NEXT 客户端。软件本体由 NexaCloud 实际运营和维护，内核由 Osmium Team 维护，本项目参加 SinoFlare NorthStar Initiative 计划。'))
              .fontSize(TextStyles.caption)
              .fontColor(C.text2(this.isDark))
              .lineHeight(20)
              .width('100%')
              .padding(14)
              .borderRadius(C.radius)
              .backgroundColor(C.cardSoft(this.isDark))
              .margin({ top: 14 })

            // ---- Tech stack -------------------------------------------------
            Row() {
              SectionHeader({ title: '技术栈', isDark: this.isDark })
            }
            .width('100%')
            .margin({ top: 22 })

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(['ArkTS', 'ArkUI', 'HarmonyOS Design', 'Osmium 1.3.1.0'],
                (item: string) => {
                  Text(item)
                    .fontSize(TextStyles.caption)
                    .fontColor(C.text2(this.isDark))
                    .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                    .borderRadius(4)
                    .backgroundColor(C.fill(this.isDark))
                    .margin({ right: 8, bottom: 8 })
                }, (item: string) => item)
            }
            .width('100%')

            // ---- Links ------------------------------------------------------
            Row() {
              SectionHeader({ title: '链接', isDark: this.isDark })
            }
            .width('100%')
            .margin({ top: 20 })

            Column() {
              this.linkRow('code', '官方 GitHub', 'github.com/NexaCloud-CN/NexaOsmium',
                'https://github.com/NexaCloud-CN/NexaOsmium', true)
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.6, color: C.line(this.isDark) })
            .clip(true)

            // ---- Versions ---------------------------------------------------
            Row() {
              SectionHeader({ title: '版本信息', isDark: this.isDark })
            }
            .width('100%')
            .margin({ top: 20 })

            Column() {
              this.versionRow('客户端版本', '1.1.0', false)
              this.versionRow('内核版本', '1.3.1.0', false)
              this.versionRow('协议版本', '1.3.1.0', false)
              this.versionRow('构建日期', '2026-12-20', false)
              this.versionRow('开源协议', 'Noncommercial 1.0', true)
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.6, color: C.line(this.isDark) })
            .clip(true)

            // ---- Changelog --------------------------------------------------
            Row() {
              SectionHeader({ title: '更新日志', isDark: this.isDark })
            }
            .width('100%')
            .margin({ top: 20 })

            Column() {
              Row({ space: 8 }) {
                Text('1.1.0')
                  .fontSize(TextStyles.body2)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(C.text(this.isDark))
                Text('Latest')
                  .fontSize(10)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C.text2(this.isDark))
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .borderRadius(4)
                  .backgroundColor(C.fill(this.isDark))
                Blank()
                Text('2026-12-20')
                  .fontSize(TextStyles.tiny)
                  .fontColor(C.text3(this.isDark))
              }
              .width('100%')
              .padding({ left: 14, right: 14, top: 13, bottom: 9 })

              this.logLine('1', '品牌升级为 NexaOsmium，启用全新 Logo、开屏与登录页')
              this.logLine('2', '重构全部页面 UI，统一浅色与深色主题')
              this.logLine('3', '新增首次启动引导：欢迎、全球语言选择与设备形态选择')
              this.logLine('4', '按设备形态适配布局，电脑形态采用 Windows 风格侧边栏')
              this.logLine('5', '应用锁默认关闭，可在设置中开启；升级为 PBKDF2-SHA256、失败次数限制与冷却锁定')
              this.logLine('6', '新增注册、找回密码、两步验证与登录密钥登录（真实接口）')
              this.logLine('7', '更新多语言文案与项目信息')
            }
            .width('100%')
            .padding({ bottom: 10 })
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.6, color: C.line(this.isDark) })
            .clip(true)

            // ---- License ----------------------------------------------------
            Row() {
              SectionHeader({ title: '开源许可', isDark: this.isDark })
            }
            .width('100%')
            .margin({ top: 20 })

            Row({ space: 12 }) {
              Stack() {
                AppIcon({ name: 'shield', iconSize: 19, color: C.text2(this.isDark), strokeWidth: 1.7 })
              }
              .width(42)
              .height(42)
              .borderRadius(8)
              .backgroundColor(C.fill(this.isDark))

              Column({ space: 4 }) {
                Text('NexaOsmium Noncommercial License 1.0')
                  .fontSize(TextStyles.body)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C.text(this.isDark))
                Text(this.tr('本项目采用 NexaOsmium 非商业许可证 1.0：允许非商业使用、修改与分发，需保留版权与许可声明；未经 NexaCloud 书面授权，禁止通过应用商店、应用市场或软件共享站以 APK、HAP、IPA 等任何安装包形式分发。'))
                  .fontSize(TextStyles.tiny)
                  .fontColor(C.text3(this.isDark))
                  .lineHeight(17)
                  .width('100%')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding(14)
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.6, color: C.line(this.isDark) })

            // ---- Team -------------------------------------------------------
            Row() {
              SectionHeader({ title: '开发与运营', isDark: this.isDark })
            }
            .width('100%')
            .margin({ top: 20 })

            Column() {
              Row({ space: 12 }) {
                Stack() {
                  Text('N')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(C.text(this.isDark))
                }
                .width(40)
                .height(40)
                .borderRadius(10)
                .backgroundColor(C.fill(this.isDark))
                .border({ width: 0.6, color: C.line(this.isDark) })

                Column({ space: 2 }) {
                  Text('NexaCloud')
                    .fontSize(TextStyles.body2)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(C.text(this.isDark))
                  Text(this.tr('运营与维护') + ' · github.com/NexaCloud-CN/NexaOsmium')
                    .fontSize(TextStyles.tiny)
                    .fontColor(C.text3(this.isDark))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                AppIcon({ name: 'external', iconSize: 14, color: C.text4(this.isDark), strokeWidth: 2 })
              }
              .width('100%')
              .padding({ left: 13, right: 13, top: 12, bottom: 12 })
              .onClick(() => this.openUrl('https://github.com/NexaCloud-CN/NexaOsmium'))

              Divider()
                .strokeWidth(0.5)
                .color(C.line(this.isDark))
                .margin({ left: 65, right: 13 })

              Row({ space: 12 }) {
                Stack() {
                  Text('O')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(C.text(this.isDark))
                }
                .width(40)
                .height(40)
                .borderRadius(10)
                .backgroundColor(C.fill(this.isDark))
                .border({ width: 0.6, color: C.line(this.isDark) })

                Column({ space: 2 }) {
                  Text('Osmium Team')
                    .fontSize(TextStyles.body2)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(C.text(this.isDark))
                  Text(this.tr('内核维护'))
                    .fontSize(TextStyles.tiny)
                    .fontColor(C.text3(this.isDark))
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 13, right: 13, top: 12, bottom: 12 })
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.6, color: C.line(this.isDark) })
            .clip(true)

            Column({ space: 6 }) {
              Row({ space: 6 }) {
                AppIcon({ name: 'sparkles', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 1.8 })
                Text('SinoFlare NorthStar Initiative')
                  .fontSize(TextStyles.tiny)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C.text2(this.isDark))
              }
              Text(this.tr('本项目为 SinoFlare NorthStar Initiative 扶持项目'))
                .fontSize(TextStyles.tiny)
                .fontColor(C.text3(this.isDark))
                .textAlign(TextAlign.Center)
              Text('NexaOsmium for HarmonyOS NEXT · © 2026 NexaCloud · Noncommercial 1.0')
                .fontSize(10)
                .fontColor(C.text4(this.isDark))
                .margin({ top: 4 })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
            .margin({ top: 26, bottom: 40 })
          }
          .width('100%')
          .constraintSize({ maxWidth: Layout.formMax(this.pageWidth) })
          .padding({ left: Layout.pagePadding(), right: Layout.pagePadding(), top: 12 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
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
