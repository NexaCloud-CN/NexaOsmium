/**
 * NexaOsmium HarmonyOS design tokens — "Ink & Paper".
 *
 * A deliberately quiet, monochrome editorial system: warm paper / charcoal
 * surfaces, hairline rules, and primary actions rendered as an ink-on-paper
 * inversion instead of saturated fills. Colour is reserved for small semantic
 * status marks.
 */
export class C {
  // Primary inversion: primary actions, selected controls and switches.
  // Dark theme = ivory on charcoal; light theme = ink on paper.
  static ink(isDark: boolean): string {
    return isDark ? '#E9E5D9' : '#1B1A17';
  }

  static inkFg(isDark: boolean): string {
    return isDark ? '#151412' : '#F7F4EC';
  }

  static inkPressed(isDark: boolean): string {
    return isDark ? '#D3CEC0' : '#34322D';
  }

  static inkSoft(isDark: boolean): string {
    return isDark ? '#262521' : '#E5E2D8';
  }

  // Neutral aliases for legacy accent slots. Nothing here is saturated.
  static brand: string = '#1B1A17';
  static brandPressed: string = '#34322D';
  static brandDeep: string = '#121110';
  static brandLight: string = '#E9E5D9';
  static brandStart: string = '#1B1A17';
  static brandEnd: string = '#1B1A17';
  static cyan: string = '#7E979B';
  static purple: string = '#9992A6';
  static pink: string = '#AE9097';
  static green: string = '#7E9B86';
  static orange: string = '#B09A73';
  static yellow: string = '#B3A571';
  static red: string = '#C4766A';
  static white: string = '#FFFFFF';

  /** Emphasis tuned for text and icons sitting directly on the canvas. */
  static brandInk(isDark: boolean): string {
    return isDark ? '#F0ECE1' : '#1B1A17';
  }

  // Surfaces: warm charcoal / warm paper.
  static bg(isDark: boolean): string {
    return isDark ? '#111110' : '#F1EFE9';
  }

  static bgAlt(isDark: boolean): string {
    return isDark ? '#111110' : '#F1EFE9';
  }

  /** App bar / navigation band. */
  static bar(isDark: boolean): string {
    return isDark ? '#111110' : '#F1EFE9';
  }

  static card(isDark: boolean): string {
    return isDark ? '#191917' : '#FAF9F5';
  }

  /** Inputs, chips and pressed rows. */
  static cardSoft(isDark: boolean): string {
    return isDark ? '#22211E' : '#E9E6DD';
  }

  static cardGlass(isDark: boolean): string {
    return isDark ? '#191917' : '#FAF9F5';
  }

  static glass(isDark: boolean): string {
    return isDark ? '#111110' : '#F1EFE9';
  }

  static glassStroke(isDark: boolean): string {
    return isDark ? '#2C2B27' : '#DCD8CC';
  }

  static glassShadow(isDark: boolean): string {
    return '#00000000';
  }

  static fill(isDark: boolean): string {
    return isDark ? '#23221F' : '#E7E4DA';
  }

  static fillStrong(isDark: boolean): string {
    return isDark ? '#33322D' : '#D5D1C5';
  }

  // Text hierarchy (warm neutral grays).
  static text(isDark: boolean): string {
    return isDark ? '#EDEAE2' : '#1A1917';
  }

  static text2(isDark: boolean): string {
    return isDark ? '#B5B1A7' : '#4B4943';
  }

  static text3(isDark: boolean): string {
    return isDark ? '#85827A' : '#7C7970';
  }

  static text4(isDark: boolean): string {
    return isDark ? '#57554F' : '#B2AEA3';
  }

  static line(isDark: boolean): string {
    return isDark ? '#282724' : '#E0DCD1';
  }

  static lineStrong(isDark: boolean): string {
    return isDark ? '#3A3833' : '#CBC6B9';
  }

  static brandSoft(isDark: boolean): string {
    return isDark ? '#262521' : '#E5E2D8';
  }

  static greenSoft(isDark: boolean): string {
    return isDark ? '#1A231D' : '#E7EDE8';
  }

  static orangeSoft(isDark: boolean): string {
    return isDark ? '#25221B' : '#EEEBE0';
  }

  static redSoft(isDark: boolean): string {
    return isDark ? '#291C1A' : '#F2E6E4';
  }

  static purpleSoft(isDark: boolean): string {
    return isDark ? '#201F24' : '#ECEAEF';
  }

  static cyanSoft(isDark: boolean): string {
    return isDark ? '#1A2223' : '#E7ECEC';
  }

  static yellowSoft(isDark: boolean): string {
    return isDark ? '#24221A' : '#EFEDE2';
  }

  static shadowColor(isDark: boolean): string {
    return '#00000000';
  }

  /** Flat page canvas (kept as a gradient token for existing call sites). */
  static pageGradient(isDark: boolean): Array<[string, number]> {
    return [[C.bg(isDark), 0.0], [C.bg(isDark), 1.0]];
  }

  // Spacing scale.
  static pagePadding: number = 20;
  static gap: number = 12;
  static sectionGap: number = 26;

  // Radius scale — tighter, print-like corners.
  static radius: number = 12;
  static radiusSmall: number = 8;
  static radiusLarge: number = 16;
  static radiusFull: number = 999;
}

/**
 * Always-dark overlay palette for the remote session HUD and control sheet.
 * Video can be any brightness, so the session chrome keeps its own neutral
 * graphite material independent of the app theme. The "accent" is ivory,
 * used as an inversion fill rather than a hue.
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
  static green: string = '#86A58E';
  static greenSoft: string = '#1B241E';
  static warn: string = '#C9AE7E';
  static danger: string = '#D08A7E';
  static dangerSoft: string = '#261C1A';
  static scrim: string = '#99000000';
}

export class TextStyles {
  static hero: number = 28;
  static title: number = 20;
  static section: number = 17;
  static body: number = 17;
  static body2: number = 15;
  static caption: number = 13;
  static tiny: number = 11;
}
