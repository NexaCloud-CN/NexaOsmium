/**
 * NexaOsmium design tokens — WinUI structure with HarmonyOS Design values.
 *
 * Desktop follows the Windows 11 / WinUI layered-neutral model: a tinted
 * window layer, raised cards, a single hairline stroke and one accent colour
 * used only for primary actions, selection and focus. HarmonyOS Design
 * contributes the 8vp spacing grid, the #0A59F7 blue, softer 12/16 radii and
 * larger touch targets. No gradients, glows or decorative shadows.
 */
export class C {
  // Primary accent: HarmonyOS blue in light, lifted for contrast in dark.
  // Existing "ink" call sites remain the single primary-action slot.
  static ink(isDark: boolean): string {
    return isDark ? '#4C8DFF' : '#0A59F7';
  }

  static inkFg(isDark: boolean): string {
    return isDark ? '#08152E' : '#FFFFFF';
  }

  static inkPressed(isDark: boolean): string {
    return isDark ? '#6AA0FF' : '#0846C4';
  }

  static inkSoft(isDark: boolean): string {
    return isDark ? '#1C2A44' : '#E7EFFE';
  }

  static accent(isDark: boolean): string {
    return C.ink(isDark);
  }

  static accentFg(isDark: boolean): string {
    return C.inkFg(isDark);
  }

  static accentSoft(isDark: boolean): string {
    return C.inkSoft(isDark);
  }

  // Legacy accent slots mapped onto the same single accent.
  static brand: string = '#0A59F7';
  static brandPressed: string = '#0846C4';
  static brandDeep: string = '#063A9E';
  static brandLight: string = '#E7EFFE';
  static brandStart: string = '#0A59F7';
  static brandEnd: string = '#0A59F7';
  static cyan: string = '#0F6CBD';
  static purple: string = '#6B4EA0';
  static pink: string = '#B04A6E';
  static green: string = '#0F7B0F';
  static orange: string = '#9D5D00';
  static yellow: string = '#8A6D00';
  static red: string = '#C42B1C';
  static white: string = '#FFFFFF';

  /** Emphasis tuned for text and icons sitting directly on the canvas. */
  static brandInk(isDark: boolean): string {
    return isDark ? '#8AB4FF' : '#0A59F7';
  }

  // Surfaces: window canvas, chrome, raised card, control fill.
  static bg(isDark: boolean): string {
    return isDark ? '#202020' : '#F5F5F5';
  }

  static bgAlt(isDark: boolean): string {
    return C.bg(isDark);
  }

  /** Title bar and navigation pane. */
  static bar(isDark: boolean): string {
    return isDark ? '#1A1A1A' : '#ECECEC';
  }

  static card(isDark: boolean): string {
    return isDark ? '#2B2B2B' : '#FFFFFF';
  }

  /** Secondary surfaces and quiet inputs. */
  static cardSoft(isDark: boolean): string {
    return isDark ? '#323232' : '#FAFAFA';
  }

  static cardGlass(isDark: boolean): string {
    return C.card(isDark);
  }

  static glass(isDark: boolean): string {
    return C.bg(isDark);
  }

  static glassStroke(isDark: boolean): string {
    return isDark ? '#3A3A3A' : '#E0E0E0';
  }

  static glassShadow(isDark: boolean): string {
    return '#00000000';
  }

  static fill(isDark: boolean): string {
    return isDark ? '#343434' : '#EDEDED';
  }

  static fillStrong(isDark: boolean): string {
    return isDark ? '#454545' : '#DFDFDF';
  }

  // Text hierarchy.
  static text(isDark: boolean): string {
    return isDark ? '#FFFFFF' : '#1B1B1B';
  }

  static text2(isDark: boolean): string {
    return isDark ? '#C5C5C5' : '#5C5C5C';
  }

  static text3(isDark: boolean): string {
    return isDark ? '#9A9A9A' : '#8A8A8A';
  }

  static text4(isDark: boolean): string {
    return isDark ? '#6E6E6E' : '#B4B4B4';
  }

  static line(isDark: boolean): string {
    return isDark ? '#3A3A3A' : '#E5E5E5';
  }

  static lineStrong(isDark: boolean): string {
    return isDark ? '#4D4D4D' : '#D0D0D0';
  }

  static brandSoft(isDark: boolean): string {
    return C.inkSoft(isDark);
  }

  static greenSoft(isDark: boolean): string {
    return isDark ? '#1A2B1E' : '#E6F4E6';
  }

  static orangeSoft(isDark: boolean): string {
    return isDark ? '#33281A' : '#FDF3E1';
  }

  static redSoft(isDark: boolean): string {
    return isDark ? '#33201E' : '#FDE7E5';
  }

  static purpleSoft(isDark: boolean): string {
    return isDark ? '#272235' : '#EFEAF7';
  }

  static cyanSoft(isDark: boolean): string {
    return isDark ? '#172A3A' : '#E5F1FB';
  }

  static yellowSoft(isDark: boolean): string {
    return isDark ? '#2E2A18' : '#FBF4DC';
  }

  static shadowColor(isDark: boolean): string {
    return '#00000000';
  }

  /** Flat page canvas (kept as a gradient token for existing call sites). */
  static pageGradient(isDark: boolean): Array<[string, number]> {
    const bg = C.bg(isDark);
    return [[bg, 0.0], [bg, 1.0]];
  }

  // 8vp spacing grid shared by phone, tablet and desktop shells.
  static pagePadding: number = 24;
  static gap: number = 12;
  static sectionGap: number = 28;

  // Radius scale — 6 for controls, 8 for cards, 12 for large panels.
  static radius: number = 8;
  static radiusSmall: number = 6;
  static radiusLarge: number = 16;
  static radiusFull: number = 999;
}

/**
 * Always-dark overlay palette for the remote session HUD and control sheet.
 * Video can be any brightness, so the session chrome keeps its own neutral
 * graphite material independent of the app theme.
 */
export class SessionC {
  static panel: string = '#F0171614';
  static panelSolid: string = '#171614';
  static card: string = '#1F1E1B';
  static field: string = '#242320';
  static stroke: string = '#302E29';
  static strokeSoft: string = '#26F0ECE2';
  static text: string = '#F4F1E9';
  static text2: string = '#B8B4AA';
  static text3: string = '#8A867D';
  static accent: string = '#EDE9DF';
  static accentSoft: string = '#262522';
  static accentInk: string = '#171614';
  static green: string = '#6CCB5F';
  static greenSoft: string = '#1B241E';
  static warn: string = '#E0B15A';
  static danger: string = '#F1707B';
  static dangerSoft: string = '#261C1A';
  static scrim: string = '#99000000';
}

export class TextStyles {
  static hero: number = 26;
  static title: number = 20;
  static section: number = 17;
  static body: number = 15;
  static body2: number = 13;
  static caption: number = 12;
  static tiny: number = 11;
}
