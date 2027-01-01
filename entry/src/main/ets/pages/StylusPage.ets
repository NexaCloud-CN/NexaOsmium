import { router } from '@kit.ArkUI';
import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { Layout } from '../common/Layout';
import { T } from '../common/I18n';
import { NavHeader } from '../components/Basics';
import { StylusInput, StylusSample, StylusTool } from '../services/StylusInput';

@Component
struct StylusMetricRow {
  @Prop label: string = '';
  @Prop value: string = '';
  @Prop isDark: boolean = false;
  @Prop last: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  build() {
    Column() {
      Row() {
        Text(this.tr(this.label))
          .fontSize(TextStyles.body2)
          .fontColor(C.text2(this.isDark))
          .layoutWeight(1)
        Text(this.value)
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text(this.isDark))
          .maxLines(1)
      }
      .width('100%')
      .height(42)

      if (!this.last) {
        Divider()
          .strokeWidth(0.5)
          .color(C.line(this.isDark))
      }
    }
    .width('100%')
  }
}

/**
 * Stylus pressure test pad.
 *
 * Draws each stroke with a width driven by the live pressure reported by
 * HarmonyOS (`TouchEvent.pressure` / `TouchObject.pressure`), and shows the
 * raw telemetry so pen hardware support can be verified on-device.
 */
@Entry
@Component
struct StylusPage {
  @StorageLink('isDark') isDark: boolean = false;
  @StorageLink('lang') lang: string = 'zh-Hans';

  @State pageWidth: number = 360;
  @State tool: StylusTool = StylusTool.Unknown;
  @State pressure: number = 0;
  @State peakPressure: number = 0;
  @State basePressure: number = 0;
  @State rawPressure: number = 0;
  @State hasRawPressure: boolean = false;
  @State tiltX: number = 0;
  @State tiltY: number = 0;
  @State posX: number = 0;
  @State posY: number = 0;
  @State hasPoint: boolean = false;
  @State penSeen: boolean = false;
  @State samples: number = 0;

  private settings: RenderingContextSettings = new RenderingContextSettings(true);
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.settings);
  private canvasW: number = 0;
  private canvasH: number = 0;
  private drawing: boolean = false;
  private lastX: number = 0;
  private lastY: number = 0;
  private lastWidth: number = 2;

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  private prepareCanvas(): void {
    this.ctx.lineCap = 'round';
    this.ctx.lineJoin = 'round';
    this.ctx.strokeStyle = C.text(this.isDark);
    this.ctx.fillStyle = C.text(this.isDark);
  }

  private clamp01(value: number): number {
    if (!Number.isFinite(value) || value <= 0) {
      return 0;
    }
    return value > 1 ? 1 : value;
  }

  private clampX(x: number): number {
    return Math.max(0, Math.min(this.canvasW, x));
  }

  private clampY(y: number): number {
    return Math.max(0, Math.min(this.canvasH, y));
  }

  private strokeWidth(normalized: number): number {
    return 2 + this.clamp01(normalized) * 16;
  }

  private drawDot(x: number, y: number, width: number): void {
    if (this.canvasW <= 0 || this.canvasH <= 0) {
      return;
    }
    const cx = this.clampX(x);
    const cy = this.clampY(y);
    this.ctx.beginPath();
    this.ctx.fillStyle = C.text(this.isDark);
    this.ctx.arc(cx, cy, width / 2, 0, Math.PI * 2);
    this.ctx.fill();
  }

  private drawSegment(fromX: number, fromY: number, toX: number, toY: number, width: number): void {
    if (this.canvasW <= 0 || this.canvasH <= 0) {
      return;
    }
    this.ctx.beginPath();
    this.ctx.strokeStyle = C.text(this.isDark);
    this.ctx.lineWidth = width;
    this.ctx.lineCap = 'round';
    this.ctx.lineJoin = 'round';
    this.ctx.moveTo(this.clampX(fromX), this.clampY(fromY));
    this.ctx.lineTo(this.clampX(toX), this.clampY(toY));
    this.ctx.stroke();
  }

  private handleTouch(event: TouchEvent): void {
    const sample: StylusSample = StylusInput.fromTouchEvent(event);
    this.samples++;
    if (sample.tool !== StylusTool.Unknown) {
      this.tool = sample.tool;
    }
    if (sample.isPen) {
      this.penSeen = true;
    }
    this.basePressure = sample.basePressure;
    this.hasRawPressure = sample.hasRawPressure;
    this.rawPressure = sample.rawPressure;
    this.tiltX = sample.tiltX;
    this.tiltY = sample.tiltY;
    if (sample.hasPoint) {
      this.hasPoint = true;
      this.posX = sample.x;
      this.posY = sample.y;
    }

    if (event.type === TouchType.Down) {
      this.drawing = true;
      this.pressure = sample.normalized;
      this.peakPressure = Math.max(this.peakPressure, this.pressure);
      if (sample.hasPoint) {
        this.lastX = sample.x;
        this.lastY = sample.y;
        this.lastWidth = this.strokeWidth(this.pressure);
        this.drawDot(sample.x, sample.y, this.lastWidth);
      }
      return;
    }

    if (event.type === TouchType.Move) {
      this.pressure = sample.normalized;
      this.peakPressure = Math.max(this.peakPressure, this.pressure);
      if (sample.hasPoint) {
        const width = this.strokeWidth(this.pressure);
        if (this.drawing) {
          this.drawSegment(this.lastX, this.lastY, sample.x, sample.y, (this.lastWidth + width) / 2);
        }
        this.lastX = sample.x;
        this.lastY = sample.y;
        this.lastWidth = width;
      }
      return;
    }

    if (event.type === TouchType.Up) {
      if (sample.hasPoint && this.drawing) {
        const width = this.strokeWidth(this.pressure);
        this.drawSegment(this.lastX, this.lastY, sample.x, sample.y, (this.lastWidth + width) / 2);
      }
      this.drawing = false;
      this.pressure = 0;
      return;
    }

    if (event.type === TouchType.Cancel) {
      this.drawing = false;
      this.pressure = 0;
    }
  }

  private clearPad(): void {
    if (this.canvasW > 0 && this.canvasH > 0) {
      this.ctx.clearRect(0, 0, this.canvasW, this.canvasH);
    }
    this.tool = StylusTool.Unknown;
    this.pressure = 0;
    this.peakPressure = 0;
    this.basePressure = 0;
    this.rawPressure = 0;
    this.hasRawPressure = false;
    this.tiltX = 0;
    this.tiltY = 0;
    this.posX = 0;
    this.posY = 0;
    this.hasPoint = false;
    this.penSeen = false;
    this.samples = 0;
    this.drawing = false;
  }

  private percentText(value: number): string {
    return Math.round(this.clamp01(value) * 100).toString() + '%';
  }

  private percentWidth(value: number): string {
    return Math.round(this.clamp01(value) * 100).toString() + '%';
  }

  private angleText(value: number): string {
    return value.toFixed(1) + '°';
  }

  private positionText(): string {
    if (!this.hasPoint) {
      return '—';
    }
    return Math.round(this.posX).toString() + ', ' + Math.round(this.posY).toString();
  }

  private rawPressureText(): string {
    if (!this.hasRawPressure) {
      return '—';
    }
    return Math.round(this.rawPressure).toString() + ' / 65535';
  }

  private toolLabel(): string {
    if (this.tool === StylusTool.Pen) {
      return this.tr('手写笔');
    }
    if (this.tool === StylusTool.Finger) {
      return this.tr('手指');
    }
    if (this.tool === StylusTool.Mouse) {
      return this.tr('鼠标');
    }
    if (this.tool === StylusTool.Other) {
      return this.tr('其他');
    }
    return '—';
  }

  private statusLabel(): string {
    if (this.penSeen) {
      return this.tr('已检测到手写笔');
    }
    if (this.samples > 0) {
      return this.tr('未检测到手写笔');
    }
    return this.tr('等待输入');
  }

  build() {
    Column() {
      Row() {
        NavHeader({
          title: '手写笔压感',
          isDark: this.isDark,
          onBack: () => router.back()
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: Layout.topInset(this.pageWidth) })

      Scroll() {
        Row() {
          Column() {
            // ---- Status card -------------------------------------------------
            Row({ space: 12 }) {
              Stack() {
                AppIcon({
                  name: 'pen',
                  iconSize: 19,
                  color: this.penSeen ? C.inkFg(this.isDark) : C.text2(this.isDark),
                  strokeWidth: 1.8
                })
              }
              .width(40)
              .height(40)
              .borderRadius(8)
              .backgroundColor(this.penSeen ? C.ink(this.isDark) : C.fill(this.isDark))

              Column({ space: 3 }) {
                Text(this.statusLabel())
                  .fontSize(TextStyles.body)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C.text(this.isDark))
                Text(this.tr('使用手写笔在下方画板书写，实时查看压力、倾斜与输入源。'))
                  .fontSize(TextStyles.caption)
                  .fontColor(C.text3(this.isDark))
                  .lineHeight(18)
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

            // ---- Canvas pad --------------------------------------------------
            Column({ space: 10 }) {
              Row() {
                Text(this.tr('压感检测画板'))
                  .fontSize(TextStyles.body)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C.text(this.isDark))
                  .layoutWeight(1)
                Text(this.tr('清空'))
                  .fontSize(TextStyles.caption)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C.text2(this.isDark))
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .borderRadius(8)
                  .backgroundColor(C.fill(this.isDark))
                  .onClick(() => this.clearPad())
              }
              .width('100%')

              Canvas(this.ctx)
                .width('100%')
                .height(238)
                .backgroundColor(C.cardSoft(this.isDark))
                .borderRadius(C.radius)
                .onReady(() => {
                  this.prepareCanvas();
                })
                .onAreaChange((oldValue: Area, newValue: Area) => {
                  this.canvasW = Number(newValue.width);
                  this.canvasH = Number(newValue.height);
                })
                .onTouch((event: TouchEvent) => {
                  this.handleTouch(event);
                })

              Row({ space: 6 }) {
                AppIcon({ name: 'pen', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 1.8 })
                Text(this.tr('在画板上书写或点按'))
                  .fontSize(TextStyles.tiny)
                  .fontColor(C.text3(this.isDark))
                  .layoutWeight(1)
              }
              .width('100%')
            }
            .width('100%')
            .padding(14)
            .margin({ top: 12 })
            .borderRadius(16)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.5, color: C.line(this.isDark) })

            // ---- Live telemetry ---------------------------------------------
            Column() {
              Row() {
                Text(this.tr('当前压力'))
                  .fontSize(TextStyles.body2)
                  .fontColor(C.text2(this.isDark))
                  .layoutWeight(1)
                Text(this.percentText(this.pressure))
                  .fontSize(TextStyles.body)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(C.text(this.isDark))
              }
              .width('100%')
              .height(42)

              Stack({ alignContent: Alignment.Start }) {
                Row()
                  .width('100%')
                  .height(8)
                  .borderRadius(4)
                  .backgroundColor(C.fill(this.isDark))
                if (this.pressure > 0) {
                  Row()
                    .width(this.percentWidth(this.pressure))
                    .height(8)
                    .borderRadius(4)
                    .backgroundColor(C.text(this.isDark))
                }
              }
              .width('100%')
              .height(8)
              .margin({ bottom: 8 })

              StylusMetricRow({
                label: '峰值压力',
                value: this.percentText(this.peakPressure),
                isDark: this.isDark
              })
              StylusMetricRow({
                label: '输入源',
                value: this.toolLabel(),
                isDark: this.isDark
              })
              StylusMetricRow({
                label: '倾斜 X',
                value: this.angleText(this.tiltX),
                isDark: this.isDark
              })
              StylusMetricRow({
                label: '倾斜 Y',
                value: this.angleText(this.tiltY),
                isDark: this.isDark
              })
              StylusMetricRow({
                label: '坐标',
                value: this.positionText(),
                isDark: this.isDark
              })
              StylusMetricRow({
                label: '原始压感',
                value: this.rawPressureText(),
                isDark: this.isDark
              })
              StylusMetricRow({
                label: '基础压感',
                value: this.basePressure.toFixed(3),
                isDark: this.isDark,
                last: true
              })
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 2, bottom: 6 })
            .margin({ top: 12 })
            .borderRadius(16)
            .backgroundColor(C.card(this.isDark))
            .border({ width: 0.5, color: C.line(this.isDark) })

            // ---- Notes -------------------------------------------------------
            Text(this.tr('原始值为系统上报的 0–65535 压感量，百分比为归一化压力。'))
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
              .lineHeight(17)
              .width('100%')
              .margin({ top: 14 })
            Text(this.tr('压感需要兼容的手写笔与设备支持；手指或鼠标输入时压力通常为 0。'))
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
              .lineHeight(17)
              .width('100%')
              .margin({ top: 6 })
            Text(this.tr('检测基于 HarmonyOS 原生手写笔事件；Osmium 串流协议暂未定义压感字段。'))
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
              .lineHeight(17)
              .width('100%')
              .margin({ top: 6, bottom: 36 })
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
    .backgroundColor(C.bg(this.isDark))
    .onAreaChange((oldArea: Area, newArea: Area) => {
      this.pageWidth = Number(newArea.width);
    })
  }
}
