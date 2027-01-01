import { common } from '@kit.AbilityKit';
import { promptAction, router } from '@kit.ArkUI';
import { C, TextStyles } from '../common/Theme';
import { AppIcon } from '../common/Icons';
import { DeviceForms, Layout } from '../common/Layout';
import { T, Languages } from '../common/I18n';
import { NavHeader, SectionHeader, SliderRow, ToggleRow, ValueRow } from '../components/Basics';
import { Store } from '../services/Store';
import { ThemeManager } from '../services/ThemeManager';
import { DeviceIdentity } from '../services/DeviceIdentity';
import { OsmiumApi } from '../services/OsmiumApi';
import { KnockShareService } from '../services/KnockShareService';
import { Device, SessionParams } from '../models/Models';

@Entry
@Component
struct SettingsPage {
  @StorageLink('isDark') isDark: boolean = false;
  @StorageLink('themeMode') themeMode: string = 'system';
  @StorageLink('fps') fps: number = 60;
  @StorageLink('resolution') resolution: string = '1080p';
  @StorageLink('codec') codec: string = '自动';
  @StorageLink('bitrate') bitrate: string = '自动';
  @StorageLink('bitrateMbps') bitrateMbps: number = 0;
  @StorageLink('controlMode') controlMode: string = '屏幕点控';
  @StorageLink('hdr') hdr: boolean = false;
  @StorageLink('yuv444') yuv444: boolean = false;
  @StorageLink('relayOnly') relayOnly: boolean = false;
  @StorageLink('conservativeNat') conservativeNat: boolean = false;
  @StorageLink('autoKeyboard') autoKeyboard: boolean = true;
  @StorageLink('pinchZoom') pinchZoom: boolean = true;
  @StorageLink('magnifier') magnifier: boolean = true;
  @StorageLink('clipboard') clipboard: boolean = true;
  @StorageLink('haptics') haptics: boolean = true;
  @StorageLink('audio') audio: boolean = true;
  @StorageLink('remoteChat') remoteChat: boolean = true;
  @StorageLink('lang') lang: string = 'zh-Hans';
  @StorageLink('deviceForm') deviceForm: string = 'phone';
  @StorageLink('uiMode') uiMode: string = 'auto';

  private tr(key: string): string {
    return T.tl(key, this.lang);
  }

  private trf(key: string, a: string, b: string = '', c: string = ''): string {
    return T.fl(key, this.lang, a, b, c);
  }

  @State pageWidth: number = 360;
  @State localName: string = '';
  @State showNameSheet: boolean = false;
  @State nameDraft: string = '';
  @State knockSwitch: boolean = false;
  @State knockListening: boolean = false;

  aboutToAppear(): void {
    this.localName = DeviceIdentity.getDeviceName();
    this.knockSwitch = Store.getBool('knock_share_enabled', false);
    this.knockListening = KnockShareService.shared().isStarted();
  }

  private modeLabel(): string {
    if (this.uiMode === 'mobile') {
      return this.tr('移动端');
    }
    if (this.uiMode === 'desktop') {
      return this.tr('桌面端');
    }
    return this.tr('自动');
  }

  private chooseUiMode(): void {
    const modes: string[] = ['auto', 'mobile', 'desktop'];
    const labels: string[] = [this.tr('自动'), this.tr('移动端'), this.tr('桌面端')];
    let selected = 0;
    for (let i = 0; i < modes.length; i++) {
      if (modes[i] === this.uiMode) {
        selected = i;
      }
    }
    TextPickerDialog.show({
      range: labels,
      selected: selected,
      onAccept: (result: TextPickerResult) => {
        if (typeof result.value === 'string') {
          const index = labels.indexOf(result.value);
          const mode = modes[index < 0 ? 0 : index];
          this.uiMode = mode;
          Store.setString('uiMode', mode);
          AppStorage.setOrCreate('uiMode', mode);
          promptAction.showToast({ message: this.tr('界面模式已更新') });
        }
      }
    });
  }

  private setKnockEnabled(value: boolean): void {
    Store.setBool('knock_share_enabled', value);
    AppStorage.setOrCreate('knockShareEnabled', value);
    this.knockSwitch = value;
    this.knockListening = false;
    if (value) {
      const context = getContext(this) as common.UIAbilityContext;
      this.knockListening = KnockShareService.shared().start(context);
      if (!this.knockListening) {
        Store.setBool('knock_share_enabled', false);
        AppStorage.setOrCreate('knockShareEnabled', false);
        this.knockSwitch = false;
      } else {
        promptAction.showToast({ message: this.tr('已完成，碰一碰即可共享屏幕') });
      }
    } else {
      KnockShareService.shared().stop();
    }
  }

  private onKnockToggle(value: boolean): void {
    if (!value) {
      this.setKnockEnabled(false);
      return;
    }
    this.knockSwitch = true;
    if (!KnockShareService.shared().isSupported()) {
      this.knockSwitch = false;
      promptAction.showToast({ message: this.tr('当前设备不支持华为分享碰一碰') });
      return;
    }
    AlertDialog.show({
      title: this.tr('开启 Beta 功能'),
      message: this.tr('碰一碰共享屏幕为 Beta 功能，暂未考虑并入主线更新。开启后，本机将作为被控端共享屏幕：两台鸿蒙设备亮屏解锁，顶部轻碰即可发送屏幕共享邀请，对方打开链接后即可连接本机。是否开启？'),
      autoCancel: true,
      primaryButton: {
        value: this.tr('取消'),
        action: () => {
          this.knockSwitch = false;
        }
      },
      secondaryButton: {
        value: this.tr('开启'),
        action: () => {
          this.setKnockEnabled(true);
        }
      }
    });
  }

  private choose(options: string[], selected: number, apply: (value: string) => void): void {
    TextPickerDialog.show({
      range: options,
      selected: selected,
      onAccept: (result: TextPickerResult) => {
        if (typeof result.value === 'string') {
          apply(result.value);
        }
      }
    });
  }

  private indexOf(options: string[], value: string): number {
    for (let i = 0; i < options.length; i++) {
      if (options[i] === value) {
        return i;
      }
    }
    return 0;
  }

  private setTheme(mode: string): void {
    const context = getContext(this) as common.UIAbilityContext;
    ThemeManager.apply(mode, context);
  }

  private themeLabel(mode: string): string {
    if (mode === 'light') {
      return this.tr('浅色');
    }
    if (mode === 'dark') {
      return this.tr('深色');
    }
    return this.tr('跟随系统');
  }

  private languageLabel(): string {
    const option = Languages.all[Languages.indexOf(this.lang)];
    return option.native;
  }

  private formLabel(): string {
    return this.tr(DeviceForms.find(this.deviceForm).label);
  }

  private chooseDeviceForm(): void {
    const options: string[] = [];
    for (let i = 0; i < DeviceForms.all.length; i++) {
      options.push(this.tr(DeviceForms.all[i].label));
    }
    let selected = 0;
    for (let i = 0; i < DeviceForms.all.length; i++) {
      if (DeviceForms.all[i].id === this.deviceForm) {
        selected = i;
      }
    }
    TextPickerDialog.show({
      range: options,
      selected: selected,
      onAccept: (result: TextPickerResult) => {
        if (typeof result.value === 'string') {
          const index = this.indexOf(options, result.value);
          const id = DeviceForms.all[index].id;
          this.deviceForm = id;
          Store.setDeviceForm(id);
          promptAction.showToast({ message: this.tr('设备形态已更新') });
        }
      }
    });
  }

  private openNameEditor(): void {
    this.nameDraft = this.localName;
    this.showNameSheet = true;
  }

  private async saveLocalName(): Promise<void> {
    const name = this.nameDraft.trim();
    if (name.length === 0) {
      promptAction.showToast({ message: this.tr('设备名称不能为空') });
      return;
    }
    this.localName = name;
    DeviceIdentity.setDeviceName(name);
    this.showNameSheet = false;
    promptAction.showToast({ message: this.tr('本机名称已更新') });
    // Mark the device list dirty right away so returning to the home tab starts
    // a refresh even if the network rename is still in flight.
    Store.setBool('devices_dirty', true);

    const localId = DeviceIdentity.getDeviceId();
    // Update the cached list immediately so the new name is visible even if the
    // network rename is still in flight.
    const cached: Device[] = Store.loadDevices();
    let cachedChanged = false;
    for (let i = 0; i < cached.length; i++) {
      if (cached[i].deviceId === localId && cached[i].customName !== name) {
        cached[i].customName = name;
        cachedChanged = true;
      }
    }
    if (cachedChanged) {
      Store.saveDevices(cached);
    }

    const session = Store.loadSession();
    if (session !== null && !session.isDemo) {
      const result = await OsmiumApi.renameDevice(session, localId, name);
      if (result.ok) {
        const devices: Device[] = Store.loadDevices();
        for (let i = 0; i < devices.length; i++) {
          if (devices[i].deviceId === localId) {
            devices[i].customName = name;
          }
        }
        Store.saveDevices(devices);
      }
    }
    // Ask the device list to refresh from the server after the rename settles.
    Store.setBool('devices_dirty', true);
  }

  @Builder
  nameSheet() {
    Column({ space: 14 }) {
      Row() {
        Text(this.tr('本机名称'))
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.text(this.isDark))
          .layoutWeight(1)

        Text(this.tr('取消'))
          .fontSize(TextStyles.body2)
          .fontColor(C.text2(this.isDark))
          .padding({ left: 12, right: 12, top: 7, bottom: 7 })
          .onClick(() => {
            this.showNameSheet = false;
          })

        Text(this.tr('保存'))
          .fontSize(TextStyles.body2)
          .fontWeight(FontWeight.Medium)
          .fontColor(C.inkFg(this.isDark))
          .padding({ left: 16, right: 16, top: 7, bottom: 7 })
          .borderRadius(6)
          .backgroundColor(C.ink(this.isDark))
          .onClick(() => {
            this.saveLocalName();
          })
      }
      .width('100%')

      Text(this.tr('这台设备在账号设备列表和会话中显示的名称'))
        .fontSize(TextStyles.caption)
        .fontColor(C.text3(this.isDark))
        .lineHeight(18)
        .width('100%')

      TextInput({ placeholder: this.tr('请输入本机名称'), text: this.nameDraft })
        .placeholderColor(C.text3(this.isDark))
        .fontColor(C.text(this.isDark))
        .fontSize(TextStyles.body2)
        .height(48)
        .maxLength(32)
        .selectAll(true)
        .defaultFocus(true)
        .borderRadius(C.radiusSmall)
        .backgroundColor(C.fill(this.isDark))
        .onChange((value: string) => {
          this.nameDraft = value;
        })
        .onSubmit(() => {
          this.saveLocalName();
        })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 6, bottom: 16 })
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
      .height(Layout.isDesktopForm() ? 46 : 50)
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
  changeLine(text: string) {
    Text(this.tr(text))
      .fontSize(TextStyles.caption)
      .fontColor(C.text3(this.isDark))
      .lineHeight(19)
      .width('100%')
  }

  @Builder
  themeSegment() {
    Row({ space: 4 }) {
      ForEach(['system', 'light', 'dark'], (mode: string) => {
        Row({ space: 5 }) {
          AppIcon({
            name: mode === 'system' ? 'phone' : (mode === 'light' ? 'sun' : 'moon'),
            iconSize: 15,
            color: this.themeMode === mode ? C.brandInk(this.isDark) : C.text2(this.isDark),
            strokeWidth: 1.8
          })
          Text(this.themeLabel(mode))
            .fontSize(TextStyles.caption)
            .fontWeight(this.themeMode === mode ? FontWeight.Medium : FontWeight.Normal)
            .fontColor(this.themeMode === mode ? C.brandInk(this.isDark) : C.text2(this.isDark))
        }
        .layoutWeight(1)
        .height(36)
        .justifyContent(FlexAlign.Center)
        .borderRadius(6)
        .backgroundColor(this.themeMode === mode ? C.card(this.isDark) : Color.Transparent)
        .hoverEffect(HoverEffect.Highlight)
        .onClick(() => this.setTheme(mode))
      }, (mode: string) => mode)
    }
    .width('100%')
    .padding(3)
    .borderRadius(8)
    .backgroundColor(C.fill(this.isDark))
  }

  build() {
    Column() {
      Row() {
        Row() {
          NavHeader({
            title: '设置',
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
          Row() {
            SectionHeader({ title: '外观', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 8 })

          this.themeSegment()

          Column() {
            ValueRow({
              icon: 'globe',
              title: '语言',
              value: this.languageLabel(),
              isDark: this.isDark,
              showDivider: false,
              onTap: () => router.pushUrl({ url: 'pages/LanguagePage' })
            })
          }
          .width('100%')
          .margin({ top: 12 })
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.5, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '设备', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            ValueRow({
              icon: 'phone',
              title: '本机名称',
              value: this.localName,
              isDark: this.isDark,
              onTap: () => this.openNameEditor()
            })
            ValueRow({
              icon: 'devices',
              title: '设备形态',
              value: this.formLabel(),
              isDark: this.isDark,
              onTap: () => this.chooseDeviceForm()
            })
            ValueRow({
              icon: 'monitor',
              title: '界面模式',
              value: this.modeLabel(),
              isDark: this.isDark,
              showDivider: false,
              onTap: () => this.chooseUiMode()
            })
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.5, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '安全', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            ValueRow({
              icon: 'key',
              title: '登录密钥',
              value: '管理',
              isDark: this.isDark,
              showDivider: false,
              onTap: () => router.pushUrl({ url: 'pages/LoginKeysPage' })
            })
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.5, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '串流质量', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            ValueRow({
              icon: 'video',
              title: '分辨率',
              value: this.resolution,
              isDark: this.isDark,
              onTap: () => this.choose(['720p', '1080p', '2K', '4K'], this.indexOf(['720p', '1080p', '2K', '4K'], this.resolution), (value: string) => {
                this.resolution = value;
                Store.setString('resolution', value);
              })
            })
            ValueRow({
              icon: 'timer',
              title: '帧率',
              value: Math.round(this.fps).toString() + ' FPS',
              isDark: this.isDark,
              onTap: () => {
                const options = ['30', '60', '90', '120', '144', '165', SessionParams.maxStreamFps.toString()];
                this.choose(options, this.indexOf(options, Math.round(this.fps).toString()), (value: string) => {
                  const parsed = Number(value);
                  this.fps = Number.isNaN(parsed) ? 60 : parsed;
                  Store.setNumber('fps', this.fps);
                });
              }
            })
            ValueRow({
              icon: 'cpu',
              title: '编解码器',
              value: this.codec,
              isDark: this.isDark,
              onTap: () => this.choose(['自动', 'H.264', 'H.265', 'AV1'], this.indexOf(['自动', 'H.264', 'H.265', 'AV1'], this.codec), (value: string) => {
                this.codec = value;
                Store.setString('codec', value);
              })
            })
            ToggleRow({
              icon: 'sun',
              title: 'HDR 输出',
              subtitle: '需要主机与显示器支持 HDR',
              accent: C.brand,
              isOn: this.hdr,
              isDark: this.isDark,
              onToggle: (value: boolean) => {
                this.hdr = value;
                Store.setBool('hdr', value);
              }
            })
            ToggleRow({
              icon: 'palette',
              title: 'YUV 4:4:4',
              subtitle: '更清晰的文字，占用更高带宽',
              accent: C.brand,
              isOn: this.yuv444,
              isDark: this.isDark,
              showDivider: false,
              onToggle: (value: boolean) => {
                this.yuv444 = value;
                Store.setBool('yuv444', value);
              }
            })
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.5, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '自定义帧率与画质', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            SliderRow({
              icon: 'timer',
              title: '帧率上限',
              valueText: Math.round(this.fps).toString() + ' FPS',
              value: this.fps,
              minValue: 24,
              maxValue: SessionParams.maxStreamFps,
              step: 1,
              accent: C.brand,
              isDark: this.isDark,
              onValue: (next: number) => {
                const value = Math.round(next);
                this.fps = value;
                Store.setNumber('fps', value);
              }
            })
            SliderRow({
              icon: 'signal',
              title: '码率上限',
              valueText: this.bitrateMbps < 0.5 ? '自动' : Math.round(this.bitrateMbps).toString() + ' Mbps',
              value: this.bitrateMbps,
              minValue: 0,
              maxValue: 100,
              step: 1,
              accent: C.brand,
              isDark: this.isDark,
              onValue: (next: number) => {
                const value = Math.round(next);
                this.bitrateMbps = value;
                Store.setNumber('bitrateMbps', value);
                Store.setString('bitrate', value === 0 ? '自动' : value.toString() + ' Mbps');
              }
            })
            Row({ space: 6 }) {
              AppIcon({ name: 'info', iconSize: 12, color: C.text3(this.isDark), strokeWidth: 1.9 })
              Text(this.tr('0 表示自动；数值越高画面越清晰，占用带宽也越多。'))
                .fontSize(TextStyles.tiny)
                .fontColor(C.text3(this.isDark))
                .layoutWeight(1)
                .lineHeight(17)
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 2, bottom: 14 })
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.5, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '网络', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            ToggleRow({
              icon: 'route',
              title: '仅使用中继',
              subtitle: '强制通过服务器转发，适合受限网络',
              accent: C.brand,
              isOn: this.relayOnly,
              isDark: this.isDark,
              onToggle: (value: boolean) => {
                this.relayOnly = value;
                Store.setBool('relayOnly', value);
              }
            })
            ToggleRow({
              icon: 'shield',
              title: '保守 NAT 模式',
              subtitle: '提高复杂网络下的连接成功率',
              accent: C.brand,
              isOn: this.conservativeNat,
              isDark: this.isDark,
              onToggle: (value: boolean) => {
                this.conservativeNat = value;
                Store.setBool('conservativeNat', value);
              }
            })
            ValueRow({
              icon: 'cloud',
              title: '信令服务器',
              value: 'api.osmiumremote.org',
              isDark: this.isDark,
              showDivider: false,
              onTap: () => promptAction.showToast({ message: this.tr('服务器地址由 NexaOsmium 官方提供') })
            })
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.5, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '控制与输入', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            ValueRow({
              icon: 'mouse',
              title: '控制模式',
              value: this.controlMode,
              isDark: this.isDark,
              onTap: () => this.choose(['屏幕点控', '触控板', '虚拟手柄'], this.indexOf(['屏幕点控', '触控板', '虚拟手柄'], this.controlMode), (value: string) => {
                this.controlMode = value;
                Store.setString('controlMode', value);
              })
            })
            ValueRow({
              icon: 'pen',
              title: '手写笔压感',
              value: '检测',
              isDark: this.isDark,
              onTap: () => router.pushUrl({ url: 'pages/StylusPage' })
            })
            ToggleRow({
              icon: 'keyboard',
              title: '自动弹出键盘',
              subtitle: '聚焦输入框时自动显示虚拟键盘',
              accent: C.brand,
              isOn: this.autoKeyboard,
              isDark: this.isDark,
              onToggle: (value: boolean) => {
                this.autoKeyboard = value;
                Store.setBool('autoKeyboard', value);
              }
            })
            ToggleRow({
              icon: 'expand',
              title: '双指缩放',
              subtitle: '在串流画面中捏合缩放',
              accent: C.brand,
              isOn: this.pinchZoom,
              isDark: this.isDark,
              onToggle: (value: boolean) => {
                this.pinchZoom = value;
                Store.setBool('pinchZoom', value);
              }
            })
            ToggleRow({
              icon: 'search',
              title: '放大镜',
              subtitle: '长按画面局部放大查看',
              accent: C.brand,
              isOn: this.magnifier,
              isDark: this.isDark,
              onToggle: (value: boolean) => {
                this.magnifier = value;
                Store.setBool('magnifier', value);
              }
            })
            ToggleRow({
              icon: 'copy',
              title: '剪贴板同步',
              subtitle: '设备之间双向同步文本',
              accent: C.brand,
              isOn: this.clipboard,
              isDark: this.isDark,
              onToggle: (value: boolean) => {
                this.clipboard = value;
                Store.setBool('clipboard', value);
              }
            })
            ToggleRow({
              icon: 'hand',
              title: '触觉反馈',
              subtitle: '操作时提供轻微振动',
              accent: C.brand,
              isOn: this.haptics,
              isDark: this.isDark,
              showDivider: false,
              onToggle: (value: boolean) => {
                this.haptics = value;
                Store.setBool('haptics', value);
              }
            })
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.5, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '音频', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            ToggleRow({
              icon: 'volume',
              title: '音频转发',
              subtitle: '将远端系统声音播放到本机',
              accent: C.brand,
              isOn: this.audio,
              isDark: this.isDark,
              onToggle: (value: boolean) => {
                this.audio = value;
                Store.setBool('audio', value);
              }
            })
            ToggleRow({
              icon: 'mic',
              title: '远程语音',
              subtitle: '允许主机端麦克风输入',
              accent: C.brand,
              isOn: this.remoteChat,
              isDark: this.isDark,
              showDivider: false,
              onToggle: (value: boolean) => {
                this.remoteChat = value;
                Store.setBool('remoteChat', value);
              }
            })
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.5, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '实验性功能', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            ToggleRow({
              icon: 'link',
              title: '碰一碰共享屏幕',
              subtitle: 'Beta 功能，暂未考虑并入主线更新',
              accent: C.brand,
              isOn: this.knockSwitch,
              isDark: this.isDark,
              showDivider: false,
              onToggle: (value: boolean) => {
                this.onKnockToggle(value);
              }
            })
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.8, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '数据', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            ValueRow({
              icon: 'trash',
              title: '清除连接历史',
              isDark: this.isDark,
              danger: true,
              onTap: () => {
                Store.clearHistory();
                promptAction.showToast({ message: this.tr('连接历史已清除') });
              }
            })
            ValueRow({
              icon: 'refresh',
              title: '恢复默认设置',
              isDark: this.isDark,
              danger: true,
              showDivider: false,
              onTap: () => {
                AlertDialog.show({
                  title: this.tr('恢复默认设置'),
                  message: this.tr('将重置所有串流、控制与外观偏好，账号与设备不会受影响。'),
                  autoCancel: true,
                  primaryButton: {
                    value: this.tr('取消'),
                    action: () => {
                    }
                  },
                  secondaryButton: {
                    value: this.tr('恢复'),
                    fontColor: C.red,
                    action: () => {
                      Store.resetSettings();
                      const context = getContext(this) as common.UIAbilityContext;
                      ThemeManager.apply('system', context);
                      promptAction.showToast({ message: this.tr('已恢复默认设置') });
                    }
                  }
                });
              }
            })
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.5, color: C.line(this.isDark) })
          .clip(true)

          Row() {
            SectionHeader({ title: '版本信息', isDark: this.isDark })
          }
          .width('100%')
          .margin({ top: 24 })

          Column() {
            this.versionRow('客户端版本', '1.2.0', false)
            this.versionRow('内核版本', '1.3.1.0', false)
            this.versionRow('构建日期', '2027-01-01', true)
          }
          .width('100%')
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.8, color: C.line(this.isDark) })
          .clip(true)

          Column({ space: 7 }) {
            Text(this.tr('更新说明'))
              .fontSize(TextStyles.body2)
              .fontWeight(FontWeight.Medium)
              .fontColor(C.text2(this.isDark))
            this.changeLine('新增碰一碰共享屏幕（Beta）')
            this.changeLine('界面布局按屏幕大小与比例自动适配，可在设置中切换')
            this.changeLine('移动端界面按 Harmony Design 重构')
            this.changeLine('优化动效、桌面端列表与设置体验')
            Text(this.tr('祝大家元旦快乐'))
              .fontSize(TextStyles.body2)
              .fontWeight(FontWeight.Medium)
              .fontColor(C.text(this.isDark))
              .margin({ top: 4 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .margin({ top: 12 })
          .borderRadius(Layout.cardRadius())
          .backgroundColor(C.card(this.isDark))
          .border({ width: 0.8, color: C.line(this.isDark) })

          Column({ space: 4 }) {
            Text('NexaOsmium · v1.2.0')
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
            Text(this.tr('设置会即时保存到本机'))
              .fontSize(TextStyles.tiny)
              .fontColor(C.text3(this.isDark))
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .margin({ top: 24, bottom: 40 })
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
    .bindSheet($$this.showNameSheet, this.nameSheet(), {
      height: 300,
      dragBar: true,
      showClose: false,
      keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
      backgroundColor: C.card(this.isDark),
      onDisappear: () => {
        this.showNameSheet = false;
      }
    })
  }
}
