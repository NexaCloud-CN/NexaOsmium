import { cryptoFramework } from '@kit.CryptoArchitectureKit';
import { Store } from './Store';

/** Result of a local app-lock verification attempt. */
export class LockCheck {
  ok: boolean = false;
  /** True when the pin was rejected; see remainingAttempts / lockedSeconds. */
  failed: boolean = false;
  remainingAttempts: number = 0;
  lockedSeconds: number = 0;
  /** True when a legacy hash was successfully upgraded after verification. */
  upgraded: boolean = false;
}

/** Snapshot of the brute-force protection state. */
export class LockState {
  locked: boolean = false;
  lockedSeconds: number = 0;
  remainingAttempts: number = 0;
}

/**
 * Local application lock.
 *
 * The 4-digit password only guards this installation: it is never sent to the
 * signaling server or written to the account. The pin is stretched with
 * PBKDF2-HMAC-SHA256 (100 000 iterations) and a random 128-bit salt, and only
 * the derived key is persisted. Consecutive failures trigger an escalating
 * cooldown so a lost device cannot be brute-forced quickly. Older installs
 * that stored a plain salted SHA-256 digest are upgraded transparently after
 * the next successful unlock.
 */
export class AppLock {
  static readonly PIN_LENGTH: number = 4;
  static readonly MAX_ATTEMPTS: number = 5;
  private static readonly SALT_BYTES: number = 16;
  private static readonly PBKDF2_ITERATIONS: number = 100000;
  private static readonly FALLBACK_ITERATIONS: number = 1200;
  private static readonly BASE_LOCK_SECONDS: number = 30;
  private static readonly MAX_LOCK_SECONDS: number = 300;

  private static asciiBytes(text: string): Uint8Array {
    const bytes = new Uint8Array(text.length);
    for (let i = 0; i < text.length; i++) {
      bytes[i] = text.charCodeAt(i) & 0xff;
    }
    return bytes;
  }

  private static hexBytes(hex: string): Uint8Array {
    const length = Math.floor(hex.length / 2);
    const bytes = new Uint8Array(length);
    for (let i = 0; i < length; i++) {
      const value = parseInt(hex.substring(i * 2, i * 2 + 2), 16);
      bytes[i] = Number.isNaN(value) ? 0 : value;
    }
    return bytes;
  }

  private static toHex(data: Uint8Array): string {
    let out = '';
    for (let i = 0; i < data.length; i++) {
      const part = data[i].toString(16);
      out += part.length === 1 ? '0' + part : part;
    }
    return out;
  }

  private static async digest(text: string): Promise<string> {
    const md = cryptoFramework.createMd('SHA256');
    const blob: cryptoFramework.DataBlob = { data: AppLock.asciiBytes(text) };
    await md.update(blob);
    const result = await md.digest();
    return AppLock.toHex(result.data);
  }

  private static async digestLegacy(salt: string, pin: string): Promise<string> {
    return AppLock.digest(salt + ':' + pin);
  }

  private static async derivePbkdf2(pin: string, saltHex: string, iterations: number): Promise<string> {
    try {
      const kdf = cryptoFramework.createKdf('PBKDF2|SHA256');
      const spec: cryptoFramework.PBKDF2Spec = {
        algName: 'PBKDF2',
        password: pin,
        salt: AppLock.hexBytes(saltHex),
        iterations: iterations,
        keySize: 32
      };
      const secret = await kdf.generateSecret(spec);
      return AppLock.toHex(secret.data);
    } catch (e) {
      return '';
    }
  }

  private static async deriveFallback(pin: string, saltHex: string): Promise<string> {
    let value = saltHex + ':' + pin;
    for (let i = 0; i < AppLock.FALLBACK_ITERATIONS; i++) {
      value = await AppLock.digest(value + ':' + i.toString(16));
    }
    return value;
  }

  private static failure(remaining: number, lockedSeconds: number): LockCheck {
    const result = new LockCheck();
    result.ok = false;
    result.failed = true;
    result.remainingAttempts = remaining;
    result.lockedSeconds = lockedSeconds;
    return result;
  }

  static isEnabled(): boolean {
    return Store.getBool('app_lock_enabled', false) && Store.getString('app_lock_hash', '').length > 0;
  }

  static status(): LockState {
    const state = new LockState();
    const until = Store.getNumber('app_lock_until', 0);
    const remainingMs = until - Date.now();
    if (AppLock.isEnabled() && remainingMs > 0) {
      state.locked = true;
      state.lockedSeconds = Math.ceil(remainingMs / 1000);
      state.remainingAttempts = 0;
      return state;
    }
    const attempts = Store.getNumber('app_lock_attempts', 0);
    state.locked = false;
    state.remainingAttempts = Math.max(0, AppLock.MAX_ATTEMPTS - attempts);
    return state;
  }

  static async setPin(pin: string): Promise<void> {
    const random = cryptoFramework.createRandom();
    const salt = AppLock.toHex(random.generateRandomSync(AppLock.SALT_BYTES).data);
    let hash = await AppLock.derivePbkdf2(pin, salt, AppLock.PBKDF2_ITERATIONS);
    let kdf = 'pbkdf2-sha256';
    let iterations = AppLock.PBKDF2_ITERATIONS;
    if (hash.length === 0) {
      hash = await AppLock.deriveFallback(pin, salt);
      kdf = 'sha256-iter';
      iterations = AppLock.FALLBACK_ITERATIONS;
    }
    Store.setString('app_lock_salt', salt);
    Store.setString('app_lock_hash', hash);
    Store.setString('app_lock_kdf', kdf);
    Store.setNumber('app_lock_iter', iterations);
    Store.setBool('app_lock_enabled', true);
    Store.setNumber('app_lock_attempts', 0);
    Store.setNumber('app_lock_strikes', 0);
    Store.setNumber('app_lock_until', 0);
  }

  private static recordFailure(): LockCheck {
    const attempts = Store.getNumber('app_lock_attempts', 0) + 1;
    if (attempts >= AppLock.MAX_ATTEMPTS) {
      const strikes = Store.getNumber('app_lock_strikes', 0) + 1;
      let seconds = AppLock.BASE_LOCK_SECONDS * strikes;
      if (seconds > AppLock.MAX_LOCK_SECONDS) {
        seconds = AppLock.MAX_LOCK_SECONDS;
      }
      Store.setNumber('app_lock_strikes', strikes);
      Store.setNumber('app_lock_attempts', 0);
      Store.setNumber('app_lock_until', Date.now() + seconds * 1000);
      return AppLock.failure(0, seconds);
    }
    Store.setNumber('app_lock_attempts', attempts);
    return AppLock.failure(AppLock.MAX_ATTEMPTS - attempts, 0);
  }

  static async verify(pin: string): Promise<LockCheck> {
    const result = new LockCheck();
    if (!AppLock.isEnabled()) {
      result.ok = true;
      return result;
    }
    const until = Store.getNumber('app_lock_until', 0);
    if (until > Date.now()) {
      return AppLock.failure(0, Math.ceil((until - Date.now()) / 1000));
    }
    const salt = Store.getString('app_lock_salt', '');
    const expected = Store.getString('app_lock_hash', '');
    const kdf = Store.getString('app_lock_kdf', '');
    let hash = '';
    const upgraded = kdf.length === 0;
    if (upgraded) {
      // Legacy install: salted single-round SHA-256.
      hash = await AppLock.digestLegacy(salt, pin);
    } else if (kdf === 'pbkdf2-sha256') {
      const iterations = Store.getNumber('app_lock_iter', AppLock.PBKDF2_ITERATIONS);
      hash = await AppLock.derivePbkdf2(pin, salt, iterations);
      if (hash.length === 0) {
        // Crypto framework unavailable: never accept a pin we cannot verify.
        return AppLock.failure(AppLock.MAX_ATTEMPTS - Store.getNumber('app_lock_attempts', 0), 0);
      }
    } else {
      hash = await AppLock.deriveFallback(pin, salt);
    }
    if (expected.length > 0 && hash === expected) {
      if (upgraded) {
        await AppLock.setPin(pin);
        result.upgraded = true;
      } else {
        Store.setNumber('app_lock_attempts', 0);
        Store.setNumber('app_lock_strikes', 0);
        Store.setNumber('app_lock_until', 0);
      }
      result.ok = true;
      return result;
    }
    return AppLock.recordFailure();
  }

  static disable(): void {
    Store.setBool('app_lock_enabled', false);
    Store.setString('app_lock_hash', '');
    Store.setString('app_lock_salt', '');
    Store.setString('app_lock_kdf', '');
    Store.setNumber('app_lock_iter', 0);
    Store.setNumber('app_lock_attempts', 0);
    Store.setNumber('app_lock_strikes', 0);
    Store.setNumber('app_lock_until', 0);
  }
}
