import { deviceInfo } from '@kit.BasicServicesKit';
import { C } from './Theme';

/** A selectable device form shown during onboarding and in Settings. */
export class DeviceFormOption {
  id: string = '';
  label: string = '';
  icon: string = '';
  desc: string = '';

  constructor(id: string, label: string, icon: string, desc: string) {
    this.id = id;
    this.label = label;
    this.icon = icon;
    this.desc = desc;
  }
}

export class DeviceForms {
  static readonly all: DeviceFormOption[] = [
    new DeviceFormOption('phone', '手机', 'phone', '单手握持，紧凑底部导航布局'),
    new DeviceFormOption('trifold', '三折叠', 'devices', '宽幅展开，内容自适应多列排布'),
    new DeviceFormOption('pc', '电脑', 'monitor', 'Windows 风格侧边栏与标题栏布局'),
    new DeviceFormOption('foldpc', '折叠电脑', 'laptop', '随窗口折叠与展开动态适配的桌面布局'),
    new DeviceFormOption('tablet', '平板', 'tablet', '大屏舒展，双栏卡片与宽松间距')
  ];

  static normalize(id: string): string {
    for (let i = 0; i < DeviceForms.all.length; i++) {
      if (DeviceForms.all[i].id === id) {
        return id;
      }
    }
    return 'phone';
  }

  static find(id: string): DeviceFormOption {
    const normalized = DeviceForms.normalize(id);
    for (let i = 0; i < DeviceForms.all.length; i++) {
      if (DeviceForms.all[i].id === normalized) {
        return DeviceForms.all[i];
      }
    }
    return DeviceForms.all[0];
  }

  static isDesktop(id: string): boolean {
    return id === 'pc' || id === 'foldpc';
  }

  static isWide(id: string): boolean {
    return id === 'tablet' || id === 'trifold';
  }
}

/**
 * Responsive helpers shared by phones, tablets, foldables and HarmonyOS PCs.
 *
 * The active device form selected during onboarding drives the shell and
 * spacing (a desktop form gets a Windows-style sidebar, foldables and tablets
 * get roomier columns), while the actual window width still governs reflow so
 * split-screen and resized windows stay usable.
 */
export class Layout {
  static isPhone(): boolean {
    return deviceInfo.deviceType === 'phone';
  }

  static isTablet(): boolean {
    return deviceInfo.deviceType === 'tablet';
  }

  static is2in1(): boolean {
    return deviceInfo.deviceType === '2in1';
  }

  /** Currently selected device form id (phone / trifold / pc / foldpc / tablet). */
  static deviceForm(): string {
    const value = AppStorage.get<string>('deviceForm');
    if (value === undefined || value.length === 0) {
      return Layout.is2in1() ? 'pc' : (Layout.isTablet() ? 'tablet' : 'phone');
    }
    return DeviceForms.normalize(value);
  }

  /** Selected shell mode: 'auto' (screen size + ratio), 'mobile' or 'desktop'. */
  static uiMode(): string {
    const value = AppStorage.get<string>('uiMode');
    if (value === undefined || value.length === 0) {
      return 'auto';
    }
    return value;
  }

  static setWindowSize(width: number, height: number): void {
    AppStorage.setOrCreate('vpWidth', width);
    AppStorage.setOrCreate('vpHeight', height);
  }

  private static autoDesktop(): boolean {
    const width = AppStorage.get<number>('vpWidth');
    const height = AppStorage.get<number>('vpHeight');
    if (width !== undefined && width > 0) {
      const h = height !== undefined && height > 0 ? height : width * 0.62;
      return width >= 960 && width / h >= 1.3;
    }
    return DeviceForms.isDesktop(Layout.deviceForm());
  }

  /**
   * Desktop shell decision. The setting can force mobile or desktop;
   * 'auto' follows the actual window width and aspect ratio so phones stay
   * mobile in landscape while PCs and wide foldables switch to the desktop
   * shell automatically.
   */
  static isDesktopForm(): boolean {
    const mode = Layout.uiMode();
    if (mode === 'desktop') {
      return true;
    }
    if (mode === 'mobile') {
      return false;
    }
    return Layout.autoDesktop();
  }

  /** Device form after applying the effective shell mode. */
  static effectiveForm(): string {
    const raw = Layout.deviceForm();
    if (Layout.isDesktopForm()) {
      return raw === 'foldpc' ? 'foldpc' : 'pc';
    }
    if (raw === 'pc' || raw === 'foldpc') {
      return 'phone';
    }
    return raw;
  }

  static isFoldForm(): boolean {
    const form = Layout.effectiveForm();
    return form === 'trifold' || form === 'foldpc';
  }

  /** Desktop forms always use the Windows-style sidebar/titlebar shell. */
  static useSidebar(vpWidth: number): boolean {
    return Layout.isDesktopForm();
  }

  /** Sidebar width; collapses to an icon rail when the window is narrow. */
  static readonly RAIL_WIDTH: number = 56;

  static sidebarWidth(vpWidth: number = 4000): number {
    if (vpWidth < 640) {
      return Layout.RAIL_WIDTH;
    }
    if (vpWidth < 820) {
      return 200;
    }
    return Layout.effectiveForm() === 'foldpc' ? 232 : 256;
  }

  /** Card radius: compact desktop corners, softer 16vp cards on mobile. */
  static cardRadius(): number {
    return Layout.isDesktopForm() ? C.radius : C.radiusLarge;
  }

  /** Phone/tablet portrait breakpoint, in vp. */
  static isCompact(vpWidth: number): boolean {
    return vpWidth < 600;
  }

  static isMedium(vpWidth: number): boolean {
    return vpWidth >= 600 && vpWidth < 1000;
  }

  static isExpanded(vpWidth: number): boolean {
    return vpWidth >= 1000;
  }

  /** Maximum reading width; keeps single-column pages comfortable on a PC. */
  static contentMax(vpWidth: number): number {
    const form = Layout.effectiveForm();
    if (form === 'pc') {
      return 1200;
    }
    if (form === 'foldpc') {
      return 1080;
    }
    if (form === 'tablet' || form === 'trifold') {
      return 1060;
    }
    if (vpWidth >= 1440) {
      return 1180;
    }
    if (vpWidth >= 1000) {
      return 1000;
    }
    return 4000;
  }

  /** Keeps form-like pages (connect, settings) readable on wide screens. */
  static formMax(vpWidth: number): number {
    const form = Layout.effectiveForm();
    if (form === 'pc') {
      return 820;
    }
    if (form === 'foldpc') {
      return 760;
    }
    if (form === 'tablet' || form === 'trifold') {
      return 720;
    }
    return vpWidth >= 900 ? 620 : 4000;
  }

  static pagePadding(): number {
    const form = Layout.effectiveForm();
    if (form === 'pc' || form === 'foldpc') {
      return 32;
    }
    if (form === 'tablet' || form === 'trifold') {
      return 24;
    }
    return 20;
  }

  /**
   * Device cards per row. Desktop can show three cards on a wide window;
   * the threshold is based on the content width, not the raw window width.
   */
  static deviceColumns(vpWidth: number): number {
    const form = Layout.effectiveForm();
    if (form === 'pc' || form === 'foldpc') {
      const pane = vpWidth < 640 ? Layout.RAIL_WIDTH : Layout.sidebarWidth(vpWidth);
      const content = vpWidth - pane - Layout.pagePadding() * 2;
      if (content >= 1040) {
        return 3;
      }
      if (content >= 600) {
        return 2;
      }
      return 1;
    }
    if (form === 'trifold' || form === 'tablet') {
      if (vpWidth >= 980) {
        return 3;
      }
      if (vpWidth >= 600) {
        return 2;
      }
      return 1;
    }
    if (vpWidth >= 900) {
      return 2;
    }
    return 1;
  }

  static deviceCardWidth(vpWidth: number): string {
    const columns = Layout.deviceColumns(vpWidth);
    if (columns === 3) {
      return '32.4%';
    }
    if (columns === 2) {
      return '49%';
    }
    return '100%';
  }

  /** Quick-launch tiles per row. */
  static quickColumns(vpWidth: number): number {
    const form = Layout.effectiveForm();
    if (form === 'trifold' || form === 'tablet') {
      if (vpWidth >= 1040) {
        return 6;
      }
      if (vpWidth >= 760) {
        return 5;
      }
      if (vpWidth >= 560) {
        return 4;
      }
      return 3;
    }
    if (form === 'pc' || form === 'foldpc') {
      if (vpWidth >= 1120) {
        return 6;
      }
      if (vpWidth >= 860) {
        return 5;
      }
      if (vpWidth >= 600) {
        return 4;
      }
      return 3;
    }
    if (vpWidth >= 1180) {
      return 6;
    }
    if (vpWidth >= 900) {
      return 5;
    }
    if (vpWidth >= 640) {
      return 4;
    }
    return 3;
  }

  static quickTileWidth(vpWidth: number): string {
    const columns = Layout.quickColumns(vpWidth);
    if (columns === 6) {
      return '15.6%';
    }
    if (columns === 5) {
      return '18.9%';
    }
    if (columns === 4) {
      return '23.6%';
    }
    return '32%';
  }

  /** Keeps the floating dock compact on wide canvases. */
  static dockMax(vpWidth: number): number {
    if (vpWidth >= 1400) {
      return 560;
    }
    if (vpWidth >= 900) {
      return 620;
    }
    return 4000;
  }

  /** Extra breathing room above content for the status bar and window chrome. */
  static topInset(vpWidth: number): number {
    if (Layout.isDesktopForm()) {
      return vpWidth < 900 ? 20 : 12;
    }
    if (vpWidth >= 1000) {
      return 20;
    }
    if (vpWidth >= 720) {
      return 26;
    }
    return 34;
  }
}
