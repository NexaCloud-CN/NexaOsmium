/**
 * Native stylus telemetry for HarmonyOS.
 *
 * ArkUI touch events expose the active input source (`SourceTool.Pen` for a
 * stylus), normalized pressure (`TouchEvent.pressure`, 0..1) and per-contact
 * pressure (`TouchObject.pressure`, 0..65535 on API 15+), plus tilt angles.
 * This helper normalizes those fields so every screen consumes the same data.
 */

export enum StylusTool {
  Unknown = 0,
  Finger = 1,
  Pen = 2,
  Mouse = 3,
  Other = 4
}

export class StylusSample {
  tool: StylusTool = StylusTool.Unknown;
  isPen: boolean = false;
  /** Normalized pressure in the 0..1 range. */
  normalized: number = 0;
  /** Raw event-level pressure (`TouchEvent.pressure`). */
  basePressure: number = 0;
  /** Per-contact pressure (`TouchObject.pressure`), 0..65535 when available. */
  rawPressure: number = 0;
  hasRawPressure: boolean = false;
  tiltX: number = 0;
  tiltY: number = 0;
  x: number = 0;
  y: number = 0;
  hasPoint: boolean = false;
}

export class StylusInput {
  static fromTouchEvent(event: TouchEvent): StylusSample {
    const sample = new StylusSample();
    sample.tool = StylusInput.toolOf(event.sourceTool);
    sample.isPen = sample.tool === StylusTool.Pen;

    const base = Number.isFinite(event.pressure) ? event.pressure : 0;
    sample.basePressure = base;
    sample.tiltX = Number.isFinite(event.tiltX) ? event.tiltX : 0;
    sample.tiltY = Number.isFinite(event.tiltY) ? event.tiltY : 0;

    let touch: TouchObject | null = null;
    if (event.touches !== undefined && event.touches.length > 0) {
      touch = event.touches[0];
    } else if (event.changedTouches !== undefined && event.changedTouches.length > 0) {
      touch = event.changedTouches[0];
    }
    if (touch !== null) {
      sample.hasPoint = true;
      sample.x = touch.x;
      sample.y = touch.y;
      if (touch.pressure !== undefined && Number.isFinite(touch.pressure)) {
        sample.rawPressure = touch.pressure;
        sample.hasRawPressure = true;
      }
    }

    sample.normalized = StylusInput.normalize(base, sample.hasRawPressure ? sample.rawPressure : -1);
    return sample;
  }

  static toolOf(sourceTool: SourceTool): StylusTool {
    if (sourceTool === SourceTool.Pen) {
      return StylusTool.Pen;
    }
    if (sourceTool === SourceTool.Finger) {
      return StylusTool.Finger;
    }
    if (sourceTool === SourceTool.MOUSE || sourceTool === SourceTool.TOUCHPAD) {
      return StylusTool.Mouse;
    }
    if (sourceTool === SourceTool.JOYSTICK) {
      return StylusTool.Other;
    }
    return StylusTool.Unknown;
  }

  /**
   * Prefer the event-level pressure (documented as 0..1, occasionally slightly
   * above 1 on some hardware) and fall back to the per-contact raw value, which
   * is 0..65535 on API 15+ (some stylus devices report a 0..1 float there).
   */
  static normalize(base: number, raw: number): number {
    let value = 0;
    if (Number.isFinite(base) && base > 0) {
      if (base > 100) {
        value = base / 65535;
      } else if (base > 1) {
        value = 1;
      } else {
        value = base;
      }
    } else if (Number.isFinite(raw) && raw > 0) {
      value = raw > 1 ? raw / 65535 : raw;
    }
    if (!Number.isFinite(value) || value <= 0) {
      return 0;
    }
    return value > 1 ? 1 : value;
  }
}
