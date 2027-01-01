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
      .height(46)
      .padding({ left: 14, right: 14 })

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
        AppIcon({ name: icon, iconSize: 18, color: C.text2(this.isDark), strokeWidth: 1.7 })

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

        AppIcon({ name: 'external', iconSize: 14, color: C.text4(this.isDark), strokeWidth: 1.9 })
      }
      .width('100%')
      .height(58)
      .padding({ left: 14, right: 14 })
      .hoverEffect(HoverEffect.Highlight)
      .onClick(() => this.openUrl(url))

      if (!last) {
        Divider()
          .strokeWidth(0.5)
          .color(C.line(this.isDark))
          .margin({ left: 44, right: 14 })
      }
    }
    .width('100%')
  }

  build() {
    Column() {
      Row() {
        Row() {
          NavHeader({
            title: '关于',
            isDark: this.isDark,
            onBack: () => router.back()
          })
        }
        .width('100%')
        .constraintSize({ maxWidth: Layout.formMax(this.pageWidth) })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ left: Layout.pagePadding(), right: Layout.pagePadding(), top: Layout.topInset(this.pageWidth) })

      Scroll() {
        Row() {
          Column() {
            // ---- Identity ---------------------------------------------------
            Column({ space: 8 }) {
              Image($r('app.media.nexa_logo'))
                .width(64)
                .height(64)
                .objectFit(ImageFit.Contain)
                .borderRadius(16)

              Text('NexaOsmium')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.text(this.isDark))
                .margin({ top: 4 })

              Text('for HarmonyOS NEXT · v1.2.0')
                .fontSize(TextStyles.caption)
                .fontColor(C.text3(this.isDark))

              Text(this.tr('Osmium 的第三方 HarmonyOS NEXT 客户端。应用由 NexaCloud 运营维护，内核由 Osmium Team 维护。'))
                .fontSize(TextStyles.caption)
                .fontColor(C.text2(this.isDark))
                .lineHeight(19)
                .textAlign(TextAlign.Center)
                .margin({ top: 8 })
            }
            .width('100%')
            .padding({ left: 24, right: 24, top: 26, bottom: 24 })
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.8, color: C.line(this.isDark) })

            // ---- Versions ---------------------------------------------------
            SectionHeader({ title: '版本信息', isDark: this.isDark })
              .margin({ top: 22 })

            Column() {
              this.versionRow('客户端版本', '1.2.0', false)
              this.versionRow('内核版本', '1.3.1.0', false)
              this.versionRow('协议版本', '1.3.1.0', false)
              this.versionRow('构建日期', '2027-01-01', false)
              this.versionRow('开源协议', 'Noncommercial 1.0', true)
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.8, color: C.line(this.isDark) })
            .clip(true)

            // ---- Links ------------------------------------------------------
            SectionHeader({ title: '链接', isDark: this.isDark })
              .margin({ top: 22 })

            Column() {
              this.linkRow('code', '官方 GitHub', 'github.com/nexacloud-cn/nexaosmium',
                'https://github.com/nexacloud-cn/nexaosmium', false)
              this.linkRow('help', '问题反馈', 'github.com/nexacloud-cn/nexaosmium/issues',
                'https://github.com/nexacloud-cn/nexaosmium/issues', true)
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.8, color: C.line(this.isDark) })
            .clip(true)

            // ---- License ----------------------------------------------------
            SectionHeader({ title: '开源许可', isDark: this.isDark })
              .margin({ top: 22 })

            Row({ space: 12 }) {
              AppIcon({ name: 'shield', iconSize: 20, color: C.text2(this.isDark), strokeWidth: 1.7 })

              Column({ space: 4 }) {
                Text('NexaOsmium Noncommercial License 1.0')
                  .fontSize(TextStyles.body2)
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
            .border({ width: 0.8, color: C.line(this.isDark) })

            // ---- Team -------------------------------------------------------
            SectionHeader({ title: '开发与运营', isDark: this.isDark })
              .margin({ top: 22 })

            Column() {
              Row({ space: 12 }) {
                Stack() {
                  Text('N')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(C.brandInk(this.isDark))
                }
                .width(38)
                .height(38)
                .borderRadius(19)
                .backgroundColor(C.inkSoft(this.isDark))

                Column({ space: 2 }) {
                  Text('NexaCloud')
                    .fontSize(TextStyles.body2)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(C.text(this.isDark))
                  Text(this.tr('运营与维护') + ' · github.com/nexacloud-cn/nexaosmium')
                    .fontSize(TextStyles.tiny)
                    .fontColor(C.text3(this.isDark))
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                AppIcon({ name: 'external', iconSize: 14, color: C.text4(this.isDark), strokeWidth: 1.9 })
              }
              .width('100%')
              .height(58)
              .padding({ left: 14, right: 14 })
              .hoverEffect(HoverEffect.Highlight)
              .onClick(() => this.openUrl('https://github.com/nexacloud-cn/nexaosmium'))

              Divider()
                .strokeWidth(0.5)
                .color(C.line(this.isDark))
                .margin({ left: 64, right: 14 })

              Row({ space: 12 }) {
                Stack() {
                  Text('O')
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(C.text2(this.isDark))
                }
                .width(38)
                .height(38)
                .borderRadius(19)
                .backgroundColor(C.fill(this.isDark))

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
              .height(58)
              .padding({ left: 14, right: 14 })
            }
            .width('100%')
            .borderRadius(C.radius)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.8, color: C.line(this.isDark) })
            .clip(true)

            Text(this.tr('祝大家元旦快乐'))
              .fontSize(TextStyles.caption)
              .fontWeight(FontWeight.Medium)
              .fontColor(C.text2(this.isDark))
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 24 })

            Text('© 2027 NexaCloud · NexaOsmium Noncommercial License 1.0')
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 6, bottom: 40 })
          }
          .width('100%')
          .constraintSize({ maxWidth: Layout.formMax(this.pageWidth) })
          .padding({ left: Layout.pagePadding(), right: Layout.pagePadding(), top: 8 })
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
