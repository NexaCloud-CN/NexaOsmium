import { deviceInfo } from '@kit.BasicServicesKit';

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

  static isDesktopForm(): boolean {
    return DeviceForms.isDesktop(Layout.deviceForm());
  }

  static isFoldForm(): boolean {
    const form = Layout.deviceForm();
    return form === 'trifold' || form === 'foldpc';
  }

  /** Desktop forms always use the Windows-style sidebar/titlebar shell. */
  static useSidebar(vpWidth: number): boolean {
    return DeviceForms.isDesktop(Layout.deviceForm());
  }

  /** Sidebar width; collapses to an icon rail on narrow windows. */
  static sidebarWidth(vpWidth: number = 4000): number {
    if (vpWidth < 560) {
      return 68;
    }
    if (vpWidth < 720) {
      return 184;
    }
    return Layout.deviceForm() === 'foldpc' ? 224 : 248;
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
    const form = Layout.deviceForm();
    if (form === 'pc' && vpWidth >= 1100) {
      return 1240;
    }
    if (form === 'foldpc' && vpWidth >= 1000) {
      return 1120;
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
    const form = Layout.deviceForm();
    if (form === 'pc') {
      return 760;
    }
    if (form === 'foldpc') {
      return 700;
    }
    if (form === 'tablet' || form === 'trifold') {
      return 680;
    }
    return vpWidth >= 900 ? 620 : 4000;
  }

  static pagePadding(): number {
    const form = Layout.deviceForm();
    if (form === 'pc' || form === 'foldpc') {
      return 28;
    }
    if (form === 'tablet' || form === 'trifold') {
      return 24;
    }
    return 20;
  }

  /** Device cards per row. */
  static deviceColumns(vpWidth: number): number {
    const form = Layout.deviceForm();
    if (form === 'trifold' || form === 'tablet') {
      if (vpWidth >= 980) {
        return 3;
      }
      if (vpWidth >= 600) {
        return 2;
      }
      return 1;
    }
    if (vpWidth >= 1120) {
      return 2;
    }
    if (vpWidth >= 720) {
      return 2;
    }
    return 1;
  }

  static deviceCardWidth(vpWidth: number): string {
    const columns = Layout.deviceColumns(vpWidth);
    if (columns === 3) {
      return '32%';
    }
    if (columns === 2) {
      return '48.8%';
    }
    return '100%';
  }

  /** Quick-launch tiles per row. */
  static quickColumns(vpWidth: number): number {
    const form = Layout.deviceForm();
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
    const form = Layout.deviceForm();
    if (form === 'pc' || form === 'foldpc') {
      return vpWidth < 900 ? 34 : 24;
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
