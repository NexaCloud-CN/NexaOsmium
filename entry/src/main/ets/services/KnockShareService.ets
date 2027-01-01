import { common } from '@kit.AbilityKit';
import { uniformTypeDescriptor as utd } from '@kit.ArkData';
import { harmonyShare, systemShare } from '@kit.ShareKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { promptAction } from '@kit.ArkUI';
import { Store } from './Store';
import { DeviceIdentity } from './DeviceIdentity';
import { HostService } from './HostService';

const DOMAIN = 0x0F1E;

/** Parsed invite carried by a knock-share link. */
export class KnockInvite {
  deviceId: string = '';
  accessCode: string = '';
  deviceName: string = '';
}

/**
 * Beta: knock-to-share screen.
 *
 * Uses Share Kit's harmonyShare.on('knockShare') capability. When two
 * HarmonyOS devices tap together, the host side builds an invite link with its
 * device code and temporary access code, starts the host service, and pushes
 * the link to the peer through Share Kit. The peer's NexaOsmium opens the link
 * and connects to the host session through the normal streaming path.
 */
export class KnockShareService {
  private static instance: KnockShareService | null = null;
  private started: boolean = false;

  private callback: (target: harmonyShare.SharableTarget) => void =
    (target: harmonyShare.SharableTarget) => {
      this.onKnock(target);
    };

  static shared(): KnockShareService {
    if (KnockShareService.instance === null) {
      KnockShareService.instance = new KnockShareService();
    }
    return KnockShareService.instance;
  }

  isStarted(): boolean {
    return this.started;
  }

  isSupported(): boolean {
    try {
      return canIUse('SystemCapability.Collaboration.HarmonyShare');
    } catch (e) {
      return false;
    }
  }

  start(context: common.UIAbilityContext): boolean {
    if (this.started) {
      return true;
    }
    if (!this.isSupported()) {
      promptAction.showToast({ message: '当前设备不支持华为分享碰一碰能力' });
      return false;
    }
    try {
      harmonyShare.on('knockShare', this.callback);
      this.started = true;
      hilog.info(DOMAIN, 'KnockShare', 'knockShare listener registered');
      return true;
    } catch (e) {
      const err = e as Error;
      hilog.error(DOMAIN, 'KnockShare', 'register failed: %{public}s', err.message ?? 'unknown');
      promptAction.showToast({ message: '无法开启碰一碰共享，请确认系统支持华为分享' });
      return false;
    }
  }

  stop(): void {
    if (!this.started) {
      return;
    }
    try {
      harmonyShare.off('knockShare', this.callback);
    } catch (e) {
      const err = e as Error;
      hilog.error(DOMAIN, 'KnockShare', 'unregister failed: %{public}s', err.message ?? 'unknown');
    }
    this.started = false;
  }

  private onKnock(target: harmonyShare.SharableTarget): void {
    try {
      // The sender becomes the controlled side: enable host mode, then share
      // its device id and current access code through the knock link.
      if (!Store.getBool('host_allowed', false)) {
        HostService.shared().setAllowed(true);
      } else {
        HostService.shared().start();
      }
      const code = HostService.shared().accessCode();
      const deviceId = DeviceIdentity.getDeviceId();
      const name = DeviceIdentity.getDeviceName();
      const link = KnockShareService.buildLink(deviceId, code, name);
      const shareData: systemShare.SharedData = new systemShare.SharedData({
        utd: utd.UniformDataType.HYPERLINK,
        content: link,
        title: name + ' · 屏幕共享',
        description: '鸿蒙碰一碰连接，访问码 ' + code
      });
      target.share(shareData).then(() => {
        promptAction.showToast({ message: '已发送屏幕共享邀请' });
      }).catch((err: Error) => {
        hilog.error(DOMAIN, 'KnockShare', 'share failed: %{public}s', err.message ?? 'unknown');
      });
    } catch (e) {
      const err = e as Error;
      hilog.error(DOMAIN, 'KnockShare', 'knock handling failed: %{public}s', err.message ?? 'unknown');
      try {
        target.reject(harmonyShare.SharableErrorCode.NO_CONTENT_ERROR);
      } catch (inner) {
      }
    }
  }

  static buildLink(deviceId: string, accessCode: string, deviceName: string): string {
    return 'nexaosmium://connect?deviceId=' + encodeURIComponent(deviceId) +
      '&code=' + encodeURIComponent(accessCode) +
      '&name=' + encodeURIComponent(deviceName);
  }

  private static safeDecode(value: string): string {
    try {
      return decodeURIComponent(value);
    } catch (e) {
      return value;
    }
  }

  static parseInvite(uri: string): KnockInvite | null {
    if (uri.indexOf('nexaosmium://connect') !== 0) {
      return null;
    }
    const q = uri.indexOf('?');
    if (q < 0) {
      return null;
    }
    const pairs = uri.substring(q + 1).split('&');
    const invite = new KnockInvite();
    for (let i = 0; i < pairs.length; i++) {
      const pair = pairs[i];
      const eq = pair.indexOf('=');
      if (eq <= 0) {
        continue;
      }
      const key = pair.substring(0, eq);
      const value = KnockShareService.safeDecode(pair.substring(eq + 1));
      if (key === 'deviceId') {
        invite.deviceId = value;
      } else if (key === 'code') {
        invite.accessCode = value;
      } else if (key === 'name') {
        invite.deviceName = value;
      }
    }
    let digits = '';
    for (let i = 0; i < invite.deviceId.length; i++) {
      const ch = invite.deviceId.charAt(i);
      if (ch >= '0' && ch <= '9') {
        digits += ch;
      }
    }
    if (digits.length !== 9) {
      return null;
    }
    invite.deviceId = digits;
    return invite;
  }
}
