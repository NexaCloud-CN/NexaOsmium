import { http } from '@kit.NetworkKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { Store } from './Store';
import {
  AccountSession,
  ApiEnvelope,
  AppsData,
  ChallengeInfo,
  ChallengeJson,
  ChallengeOutcome,
  CodeOutcome,
  Device,
  DeviceJson,
  DeviceListOutcome,
  DevicesData,
  DeviceUpdateData,
  LoginData,
  LoginKeyCreateOutcome,
  LoginKeyItem,
  LoginKeyJson,
  LoginKeyListOutcome,
  LoginOutcome,
  LtokenData,
  OAuthBindingsData,
  OAuthBindingsJson,
  OAuthBindingsOutcome,
  OAuthProvidersData,
  OAuthProvidersJson,
  OAuthProvidersOutcome,
  OAuthStartData,
  OAuthStartJson,
  OAuthStartOutcome,
  OAuthStatusData,
  OAuthStatusJson,
  OAuthStatusOutcome,
  QuickApp,
  QuickAppJson,
  QuickAppOutcome,
  RecoveryChannel,
  RecoveryLookupOutcome,
  RegisterConfig
} from '../models/Models';

interface RegisterConfigJson {
  enabled?: boolean;
  verify_email?: boolean;
}

interface RecoveryChannelJson {
  channel?: string;
  masked?: string;
}

interface RecoveryLookupJson {
  recovery_token?: string;
  expires_in?: number;
  channels?: Object;
}

interface LoginKeyCreateJson {
  id?: string;
  name?: string;
  key_prefix?: string;
  login_key?: string;
}

const BASE_URL: string = 'https://api.osmiumremote.org';
const CLIENT_VERSION: string = '1.3.1.0';

export class ActionResult {
  ok: boolean = false;
  message: string = '';

  static success(): ActionResult {
    const r = new ActionResult();
    r.ok = true;
    return r;
  }

  static failure(message: string): ActionResult {
    const r = new ActionResult();
    r.ok = false;
    r.message = message;
    return r;
  }
}

class HttpOutcome {
  reachable: boolean = false;
  code: number = 0;
  body: string = '';
  error: string = '';
}

export class OsmiumApi {
  // When the server rate-limits the token refresh endpoint, hammering it on
  // every reload only extends the ban. Keep a short local cooldown instead and
  // report the real reason so the UI does not claim the login expired.
  private static refreshBlockedUntil: number = 0;
  private static lastRefreshError: string = '';

  static lastRefreshFailure(): string {
    return OsmiumApi.lastRefreshError;
  }

  static baseUrl(): string {
    return BASE_URL;
  }

  private static baseHeaders(): Record<string, string> {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Client-Version': CLIENT_VERSION
    };
  }

  private static ltokenHeaders(session: AccountSession): Record<string, string> {
    const headers = OsmiumApi.baseHeaders();
    if (session.ltoken.length > 0) {
      headers['X-LToken'] = session.ltoken;
    }
    return headers;
  }

  private static stokenHeaders(session: AccountSession): Record<string, string> {
    const headers = OsmiumApi.baseHeaders();
    if (session.stoken.length > 0) {
      headers['X-SToken'] = session.stoken;
    }
    return headers;
  }

  private static async request(url: string, method: http.RequestMethod, body: string,
    headers: Record<string, string>): Promise<HttpOutcome> {
    const outcome = new HttpOutcome();
    const request = http.createHttp();
    try {
      const options: http.HttpRequestOptions = {
        method: method,
        header: headers,
        connectTimeout: 15000,
        readTimeout: 20000,
        expectDataType: http.HttpDataType.STRING
      };
      if (body.length > 0) {
        options.extraData = body;
      }
      const response = await request.request(url, options);
      outcome.reachable = true;
      outcome.code = response.responseCode;
      if (typeof response.result === 'string') {
        outcome.body = response.result;
      } else if (response.result !== undefined && response.result !== null) {
        outcome.body = JSON.stringify(response.result);
      }
      if (response.responseCode < 200 || response.responseCode >= 300) {
        outcome.error = 'HTTP ' + response.responseCode.toString();
      }
    } catch (e) {
      const err = e as BusinessError;
      outcome.reachable = false;
      outcome.error = err.message === undefined ? '网络不可用' : err.message;
    } finally {
      request.destroy();
    }
    return outcome;
  }

  private static async send(path: string, method: http.RequestMethod, body: string,
    session: AccountSession | null): Promise<HttpOutcome> {
    const headers = session === null ? OsmiumApi.baseHeaders() : OsmiumApi.ltokenHeaders(session);
    return OsmiumApi.request(BASE_URL + path, method, body, headers);
  }

  private static envelope(body: string): ApiEnvelope | null {
    if (body.length === 0) {
      return null;
    }
    try {
      return JSON.parse(body) as ApiEnvelope;
    } catch (e) {
      return null;
    }
  }

  private static serverCode(envelope: ApiEnvelope): number {
    return envelope.code === undefined ? 0 : envelope.code;
  }

  private static describeError(code: number, httpCode: number, serverMessage: string): string {
    switch (code) {
      case 1003:
        return '请求内容过大';
      case 1004:
        return '邮箱格式不正确';
      case 1005:
        return '密码不正确';
      case 1006:
        return '验证码格式不正确';
      case 1007:
        return '用户名不合法';
      case 1009:
      case 4024:
        return '设备 ID 无效，请在设置中重置本机设备 ID';
      case 2001:
      case 2010:
        return '登录状态已失效，请重新登录';
      case 2002:
        return '邮箱或密码不正确';
      case 2003:
        return '该邮箱已注册';
      case 2004:
        return '账号不存在';
      case 2005:
      case 2006:
        return '账号已被锁定，请先解锁';
      case 2008:
        return '邮箱与账号不匹配，请输入完整邮箱确认';
      case 2009:
        return '设备数量已达上限';
      case 2011:
        return '本机已被主机端拉黑';
      case 2012:
        return '账号资料不完整，请先在手机上完善';
      case 2013:
      case 2020:
        return '请先绑定邮箱';
      case 1014:
        return '不支持该登录方式';
      case 2015:
        return '该账号已绑定其他Osmium账号';
      case 2016:
        return '当前账号已绑定该平台';
      case 2017:
        return '两步验证已开启';
      case 2018:
        return '两步验证未开启';
      case 2019:
        return '请输入有效的登录密钥';
      case 3001:
      case 3002:
      case 3020:
        return '安全验证已失效，请重新登录';
      case 3004:
      case 3005:
        return '安全验证失败，请重试';
      case 3007:
        return '验证码已过期，请重新获取';
      case 3008:
      case 3019:
        return '验证码不正确，请重试';
      case 3009:
        return '验证码错误次数过多，请重新获取';
      case 3010:
      case 3022:
      case 4001:
      case 4003:
      case 4025:
        return '请求过于频繁，请稍后再试';
      case 3006:
      case 3011:
      case 3012:
      case 3013:
      case 3014:
      case 3015:
      case 3016:
      case 3029:
        return '验证已过期，请重新登录';
      case 3017:
        return '登录授权已超时，请重试';
      case 3018:
        return '登录授权未完成，请重试';
      case 3021:
        return '验证已过期，请重新查找账号';
      case 4002:
        return '今日操作次数已达上限，请明天再试';
      case 4017:
        return '密码重置过于频繁，请稍后再试';
      case 4022:
        return '登录密钥数量已达上限';
      case 4026:
        return '今日注册次数已达上限，请明天再试';
      case 4023:
        return '客户端版本过旧，请更新后再试';
      case 5001:
      case 5002:
      case 5003:
      case 5004:
      case 5005:
      case 5006:
        return 'Osmium 服务器暂时不可用，请稍后再试';
      case 5007:
        return '暂不支持该登录方式，请稍后再试或使用邮箱登录';
    }
    if (httpCode === 426) {
      return '客户端版本过旧，请更新后再试';
    }
    if (httpCode === 423) {
      return '账号已被锁定，请先解锁';
    }
    if (httpCode === 429) {
      return '请求过于频繁，请稍后再试';
    }
    if (serverMessage.length > 0 && serverMessage !== 'error') {
      return serverMessage;
    }
    return '请求失败，请稍后重试';
  }

  private static errorMessage(envelope: ApiEnvelope, httpCode: number, fallback: string): string {
    let message = '';
    if (envelope.message !== undefined && envelope.message.length > 0) {
      message = envelope.message;
    } else if (envelope.error !== undefined && envelope.error.length > 0) {
      message = envelope.error;
    }
    const code = OsmiumApi.serverCode(envelope);
    if (code !== 0) {
      const described = OsmiumApi.describeError(code, httpCode, message);
      if (described.length > 0) {
        return described;
      }
    }
    if (httpCode >= 500) {
      return 'Osmium 服务器暂时不可用，请稍后再试';
    }
    return message.length > 0 ? message : fallback;
  }

  private static sessionFromLoginData(email: string, data: LoginData): AccountSession {
    const session = new AccountSession();
    session.email = data.email !== undefined && data.email.length > 0 ? data.email : email;
    session.username = data.username === undefined ? '' : data.username;
    session.userId = data.user_id === undefined ? '' : data.user_id;
    session.avatarData = data.avatar_data === undefined ? '' : data.avatar_data;
    session.stoken = data.stoken === undefined ? '' : data.stoken;
    session.ltoken = data.ltoken === undefined ? '' : data.ltoken;
    const now = Math.floor(Date.now() / 1000);
    session.stokenExpiresAt = now + (data.stoken_expires_in === undefined ? 3600 : data.stoken_expires_in);
    session.ltokenExpiresAt = now + (data.ltoken_expires_in === undefined ? 2592000 : data.ltoken_expires_in);
    return session;
  }

  /**
   * Turn a login-family envelope (login, register confirm, 2FA verify, login
   * key, recovery login) into a LoginOutcome. Handles captcha challenges and
   * the two-factor hand-off exactly like the Android client.
   */
  private static loginOutcomeFromEnvelope(envelope: ApiEnvelope, httpCode: number,
    fallbackEmail: string): LoginOutcome {
    const outcome = new LoginOutcome();
    const code = OsmiumApi.serverCode(envelope);
    const data = envelope.data as LoginData | undefined;
    if (code === 100) {
      const challenge = ChallengeInfo.fromJson(envelope.data as ChallengeJson);
      if (!challenge.isValid()) {
        outcome.message = '安全验证信息不完整，请重试';
        return outcome;
      }
      outcome.challenge = challenge;
      outcome.message = '需要完成安全验证';
      return outcome;
    }
    if (code === 101) {
      outcome.message = '安全验证尚未完成，请重试';
      return outcome;
    }
    if (code === 102) {
      outcome.need2fa = true;
      outcome.twoFaToken = data !== undefined && data.two_fa_token !== undefined ? data.two_fa_token : '';
      outcome.message = '该账号已开启两步验证，请输入身份验证器验证码';
      return outcome;
    }
    if (envelope.ok !== true) {
      outcome.message = OsmiumApi.errorMessage(envelope, httpCode, '邮箱或密码不正确');
      return outcome;
    }
    if (data === undefined || data === null) {
      outcome.message = '服务器未返回登录数据，请稍后重试';
      return outcome;
    }
    const session = OsmiumApi.sessionFromLoginData(fallbackEmail, data);
    if (session.stoken.length === 0) {
      outcome.message = '服务器未返回登录令牌，请稍后重试';
      return outcome;
    }
    outcome.ok = true;
    outcome.session = session;
    outcome.message = '登录成功';
    return outcome;
  }

  private static async loginFamily(path: string, payload: Record<string, string>,
    fallbackEmail: string, fallbackMessage: string): Promise<LoginOutcome> {
    const res = await OsmiumApi.send(path, http.RequestMethod.POST, JSON.stringify(payload), null);
    if (!res.reachable) {
      const outcome = new LoginOutcome();
      outcome.message = res.error.length > 0 ? res.error : '无法连接 Osmium 服务器';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      const outcome = new LoginOutcome();
      outcome.message = '服务器返回了无法解析的数据';
      return outcome;
    }
    const outcome = OsmiumApi.loginOutcomeFromEnvelope(envelope, res.code, fallbackEmail);
    if (!outcome.ok && !outcome.need2fa && outcome.challenge === null && envelope.ok !== true) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, fallbackMessage);
    }
    return outcome;
  }

  static async login(email: string, password: string, deviceId: string, deviceName: string,
    osVersion: string, deviceSecret: string): Promise<LoginOutcome> {
    const payload: Record<string, string> = {
      'email': email,
      'password': password,
      'device_id': deviceId,
      'device_name': deviceName,
      'os_version': osVersion,
      'device_secret': deviceSecret
    };
    return OsmiumApi.loginFamily('/api/auth/login', payload, email, '邮箱或密码不正确');
  }

  static async verifyTwoFa(twoFaToken: string, code: string): Promise<LoginOutcome> {
    const payload: Record<string, string> = {
      'two_fa_token': twoFaToken.trim(),
      'code': code.trim()
    };
    return OsmiumApi.loginFamily('/api/auth/login/2fa/verify', payload, '', '两步验证失败，请重试');
  }

  static async loginWithKey(loginKey: string, deviceId: string, deviceName: string,
    osVersion: string, deviceSecret: string): Promise<LoginOutcome> {
    const payload: Record<string, string> = {
      'login_key': loginKey.trim(),
      'device_id': deviceId,
      'device_name': deviceName,
      'os_version': osVersion,
      'device_secret': deviceSecret
    };
    return OsmiumApi.loginFamily('/api/auth/login/key', payload, '', '登录密钥无效');
  }

  /**
   * Poll the captcha challenge created by a login attempt.
   * Code 101 (or state: pending) means the user is still solving it.
   */
  static async pollChallenge(challenge: ChallengeInfo, email: string): Promise<ChallengeOutcome> {
    const outcome = new ChallengeOutcome();
    if (!challenge.isValid()) {
      outcome.message = '安全验证已失效，请重新登录';
      return outcome;
    }
    const url = BASE_URL + '/api/auth/challenge/status?challenge_id=' +
      encodeURIComponent(challenge.challengeId) + '&wait=1';
    const headers: Record<string, string> = {
      'Accept': 'application/json',
      'X-Client-Version': CLIENT_VERSION,
      'X-Challenge-Secret': challenge.challengeSecret
    };
    const res = await OsmiumApi.request(url, http.RequestMethod.GET, '', headers);
    if (!res.reachable) {
      outcome.networkError = true;
      outcome.message = res.error.length > 0 ? res.error : '网络连接中断';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '验证服务返回异常数据';
      return outcome;
    }
    const code = OsmiumApi.serverCode(envelope);
    const rawData = envelope.data as ChallengeJson | undefined;
    const state = rawData === undefined || rawData.state === undefined ? '' : rawData.state;
    if (code === 101 || state === 'pending') {
      outcome.pending = true;
      outcome.message = '等待安全验证完成';
      return outcome;
    }
    if (envelope.ok !== true || code !== 0) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, '安全验证失败，请重试');
      return outcome;
    }
    const data = envelope.data as LoginData;
    if (data === undefined || data === null) {
      outcome.ok = false;
      outcome.verified = true;
      outcome.message = '安全验证已通过';
      return outcome;
    }
    const twoFa = data.two_fa_token === undefined ? '' : data.two_fa_token;
    const rawStoken = data.stoken === undefined ? '' : data.stoken;
    if (twoFa.length > 0 && rawStoken.length === 0) {
      outcome.ok = false;
      outcome.verified = true;
      outcome.need2fa = true;
      outcome.twoFaToken = twoFa;
      outcome.message = '该账号已开启两步验证，请输入身份验证器验证码';
      return outcome;
    }
    const session = OsmiumApi.sessionFromLoginData(email, data);
    if (session.stoken.length === 0) {
      outcome.ok = false;
      outcome.verified = true;
      outcome.message = '安全验证已通过，但未获取到登录令牌';
      return outcome;
    }
    outcome.ok = true;
    outcome.verified = true;
    outcome.session = session;
    outcome.message = '登录成功';
    return outcome;
  }

  static async refreshLtoken(session: AccountSession, force: boolean): Promise<boolean> {
    OsmiumApi.lastRefreshError = '';
    if (session.isDemo || session.stoken.length === 0) {
      return false;
    }
    if (!force && session.isLtokenValid()) {
      return true;
    }
    if (Date.now() < OsmiumApi.refreshBlockedUntil) {
      OsmiumApi.lastRefreshError = '请求过于频繁，请稍后再试';
      return false;
    }
    const res = await OsmiumApi.request(
      BASE_URL + '/api/auth/ltoken',
      http.RequestMethod.POST,
      '{}',
      OsmiumApi.stokenHeaders(session)
    );
    if (!res.reachable) {
      OsmiumApi.lastRefreshError = '网络连接中断';
      return false;
    }
    if (res.code === 429) {
      // The server usually asks for ~7 minutes; a 2 minute local backoff is
      // enough to stop the refresh storm without freezing the whole session.
      OsmiumApi.refreshBlockedUntil = Date.now() + 120000;
      OsmiumApi.lastRefreshError = '请求过于频繁，请稍后再试';
      return false;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null || envelope.ok !== true || OsmiumApi.serverCode(envelope) !== 0) {
      return false;
    }
    const data = envelope.data as LtokenData;
    const now = Math.floor(Date.now() / 1000);
    if (data.ltoken !== undefined && data.ltoken.length > 0) {
      session.ltoken = data.ltoken;
    }
    if (data.stoken !== undefined && data.stoken.length > 0) {
      session.stoken = data.stoken;
    }
    const ltokenTtl = data.expires_in !== undefined ? data.expires_in : data.ltoken_expires_in;
    if (ltokenTtl !== undefined) {
      session.ltokenExpiresAt = now + ltokenTtl;
    } else {
      // Some server builds omit expires_in; assume one day so the local check
      // does not immediately force another refresh on the next screen.
      session.ltokenExpiresAt = now + 86400;
    }
    if (data.stoken_expires_in !== undefined) {
      session.stokenExpiresAt = now + data.stoken_expires_in;
    } else if (session.stokenExpiresAt <= now) {
      session.stokenExpiresAt = now + 86400;
    }
    if (session.ltoken.length > 0) {
      Store.saveSession(session);
      return true;
    }
    return false;
  }

  private static async authedSend(path: string, method: http.RequestMethod, body: string,
    session: AccountSession): Promise<HttpOutcome> {
    let res = await OsmiumApi.send(path, method, body, session);
    const expired = res.reachable && (res.code === 401 || res.code === 403);
    if (expired) {
      const rotated = await OsmiumApi.refreshLtoken(session, true);
      if (rotated) {
        res = await OsmiumApi.send(path, method, body, session);
      }
    }
    // A 2xx proves the server still accepts this ltoken. Heal a stale local
    // expiry so the connect flow does not try to refresh on every launch.
    if (res.reachable && res.code >= 200 && res.code < 300 && !session.isLtokenValid()) {
      session.ltokenExpiresAt = Math.floor(Date.now() / 1000) + 86400;
      Store.saveSession(session);
    }
    return res;
  }

  static async fetchDevices(session: AccountSession): Promise<DeviceListOutcome> {
    const outcome = new DeviceListOutcome();
    if (session.isDemo) {
      outcome.message = '登录状态已过期，请重新登录';
      return outcome;
    }
    // Do not pre-emptively refresh based on the locally stored expiry: the
    // refresh endpoint is rate limited, and the server is the authority on
    // whether an ltoken is still good. A real 401 triggers a refresh below.
    if (session.ltoken.length === 0) {
      outcome.message = '登录状态已过期，请重新登录';
      return outcome;
    }
    const res = await OsmiumApi.authedSend('/api/account/devices', http.RequestMethod.GET, '', session);
    outcome.rateLimited = res.code === 429;
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '无法获取设备列表';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '设备数据格式异常';
      return outcome;
    }
    if (envelope.ok !== true) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, '无法获取设备列表');
      return outcome;
    }
    let raw: Object | undefined = undefined;
    if (envelope.data !== undefined) {
      const data = envelope.data as DevicesData;
      if (data.devices !== undefined) {
        raw = data.devices;
      }
    }
    if (raw === undefined && envelope.devices !== undefined) {
      raw = envelope.devices;
    }
    const list: Device[] = [];
    if (raw !== undefined && Array.isArray(raw)) {
      const items = raw as Object[];
      for (let i = 0; i < items.length; i++) {
        list.push(Device.fromJson(items[i] as DeviceJson));
      }
    }
    outcome.ok = true;
    outcome.devices = list;
    return outcome;
  }

  static async fetchQuickApps(session: AccountSession): Promise<QuickAppOutcome> {
    const outcome = new QuickAppOutcome();
    if (session.isDemo) {
      outcome.message = '登录状态已过期，请重新登录';
      return outcome;
    }
    if (session.ltoken.length === 0) {
      outcome.message = '登录状态已过期，请重新登录';
      return outcome;
    }
    const res = await OsmiumApi.authedSend('/api/account/quick-launch/apps', http.RequestMethod.GET, '', session);
    outcome.rateLimited = res.code === 429;
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '无法获取快捷启动列表';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '快捷启动数据格式异常';
      return outcome;
    }
    if (envelope.ok !== true) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, '无法获取快捷启动列表');
      return outcome;
    }
    let raw: Object | undefined = undefined;
    if (envelope.data !== undefined) {
      const data = envelope.data as AppsData;
      if (data.apps !== undefined) {
        raw = data.apps;
      }
    }
    if (raw === undefined && envelope.apps !== undefined) {
      raw = envelope.apps;
    }
    const apps: QuickApp[] = [];
    if (raw !== undefined && Array.isArray(raw)) {
      const items = raw as Object[];
      for (let i = 0; i < items.length; i++) {
        const item = items[i] as QuickAppJson;
        const app = new QuickApp();
        app.id = item.id?.toString() ?? '';
        app.userId = session.userId;
        app.exePath = (item.exe_path ?? item.exePath ?? '').trim();
        app.allowed = (item.allow_quick_launch ?? item.allowQuickLaunch) !== false &&
          (item.allow_remote ?? item.allowRemote) !== false;
        app.name = item.name === undefined || item.name === null ? '未命名应用' : item.name.toString();
        const deviceId = item.device_id !== undefined ? item.device_id : item.deviceId;
        app.deviceId = deviceId === undefined || deviceId === null ? '' : deviceId.toString();
        const deviceName = item.device_name !== undefined ? item.device_name : item.deviceName;
        app.deviceName = deviceName === undefined || deviceName === null ? '' : deviceName.toString();
        const online = item.device_online !== undefined ? item.device_online : item.deviceOnline;
        app.online = online === true;
        app.category = '快捷启动';
        app.icon = 'bolt';
        app.glyph = app.name.length > 0 ? app.name.substring(0, 1).toUpperCase() : 'A';
        app.colorA = '#1B1A17';
        app.colorB = '#1B1A17';
        apps.push(app);
      }
    }
    outcome.ok = true;
    outcome.apps = apps;
    return outcome;
  }

  static async renameDevice(session: AccountSession, deviceId: string, name: string): Promise<ActionResult> {
    if (session.isDemo) {
      return ActionResult.failure('登录状态已过期，请重新登录');
    }
    const payload: Record<string, string> = {
      'device_id': deviceId,
      'custom_name': name
    };
    return OsmiumApi.action('/api/account/devices/rename', payload, session, '重命名失败');
  }

  static async removeDevice(session: AccountSession, deviceId: string): Promise<ActionResult> {
    if (session.isDemo) {
      return ActionResult.failure('登录状态已过期，请重新登录');
    }
    const payload: Record<string, string> = {
      'device_id': deviceId
    };
    return OsmiumApi.action('/api/account/devices/remove', payload, session, '移除设备失败');
  }

  static async requestDeviceUpdate(session: AccountSession, deviceId: string): Promise<string> {
    if (session.isDemo) return 'unavailable';
    const payload: Record<string, string> = { 'device_id': deviceId };
    const reply = await OsmiumApi.authedSend('/api/account/devices/update', http.RequestMethod.POST,
      JSON.stringify(payload), session);
    if (!reply.reachable) return 'unconfirmed';
    const envelope = OsmiumApi.envelope(reply.body);
    if (envelope === null || envelope.ok !== true || envelope.data === undefined) return 'failed';
    return (envelope.data as DeviceUpdateData).status ?? 'failed';
  }

  static async powerDevice(session: AccountSession, deviceId: string, action: string): Promise<ActionResult> {
    if (session.isDemo) {
      return ActionResult.failure('登录状态已过期，请重新登录');
    }
    const payload: Record<string, string> = {
      'device_id': deviceId,
      'action': action
    };
    return OsmiumApi.action('/api/account/devices/power', payload, session, '电源操作失败');
  }

  // ---- Registration, recovery, 2FA and login keys (ported from the Android client) ----

  private static codeOutcome(res: HttpOutcome, fallback: string): CodeOutcome {
    const outcome = new CodeOutcome();
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '网络不可用';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '服务器返回异常';
      return outcome;
    }
    const code = OsmiumApi.serverCode(envelope);
    if (code === 100) {
      const challenge = ChallengeInfo.fromJson(envelope.data as ChallengeJson);
      if (challenge.isValid()) {
        outcome.challenge = challenge;
        outcome.message = '需要完成安全验证';
        return outcome;
      }
    }
    if (envelope.ok === true && code === 0) {
      outcome.ok = true;
      return outcome;
    }
    outcome.message = OsmiumApi.errorMessage(envelope, res.code, fallback);
    return outcome;
  }

  static async registrationConfig(): Promise<RegisterConfig> {
    const config = new RegisterConfig();
    const res = await OsmiumApi.request(BASE_URL + '/api/auth/registration-config',
      http.RequestMethod.GET, '', OsmiumApi.baseHeaders());
    if (!res.reachable) {
      return config;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null || envelope.ok !== true || envelope.data === undefined) {
      return config;
    }
    const data = envelope.data as RegisterConfigJson;
    config.enabled = data.enabled !== false;
    config.verifyEmail = data.verify_email !== false;
    return config;
  }

  static async startRegisterSendCode(email: string): Promise<CodeOutcome> {
    const payload: Record<string, string> = { 'email': email.trim() };
    const res = await OsmiumApi.send('/api/auth/register/send-code', http.RequestMethod.POST,
      JSON.stringify(payload), null);
    return OsmiumApi.codeOutcome(res, '验证码发送失败，请稍后重试');
  }

  static async completeRegister(email: string, code: string, password: string, username: string,
    deviceId: string, deviceName: string, osVersion: string, deviceSecret: string): Promise<LoginOutcome> {
    const payload: Record<string, string> = {
      'email': email.trim(),
      'username': username.trim(),
      'password': password,
      'code': code.trim(),
      'device_id': deviceId,
      'device_name': deviceName,
      'os_version': osVersion,
      'device_secret': deviceSecret
    };
    return OsmiumApi.loginFamily('/api/auth/register/confirm', payload, email.trim(), '注册失败，请稍后重试');
  }

  static async lookupRecovery(email: string): Promise<RecoveryLookupOutcome> {
    const outcome = new RecoveryLookupOutcome();
    const payload: Record<string, string> = { 'email': email.trim() };
    const res = await OsmiumApi.send('/api/auth/recovery/lookup', http.RequestMethod.POST,
      JSON.stringify(payload), null);
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '网络不可用';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '服务器返回异常';
      return outcome;
    }
    if (envelope.ok !== true || OsmiumApi.serverCode(envelope) !== 0 || envelope.data === undefined) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, '未找到该账号');
      return outcome;
    }
    const data = envelope.data as RecoveryLookupJson;
    outcome.token = data.recovery_token ?? '';
    outcome.expiresIn = data.expires_in ?? 600;
    if (data.channels !== undefined && Array.isArray(data.channels)) {
      const items = data.channels as Object[];
      for (let i = 0; i < items.length; i++) {
        const raw = items[i] as RecoveryChannelJson;
        const channel = new RecoveryChannel();
        channel.channel = raw.channel ?? 'primary';
        channel.masked = raw.masked ?? '';
        outcome.channels.push(channel);
      }
    }
    outcome.ok = outcome.token.length > 0 && outcome.channels.length > 0;
    if (!outcome.ok && outcome.message.length === 0) {
      outcome.message = '没有可用的找回方式';
    }
    return outcome;
  }

  static async sendResetCode(recoveryToken: string, channel: string, confirmEmail: string): Promise<CodeOutcome> {
    const payload: Record<string, string> = {
      'recovery_token': recoveryToken.trim(),
      'channel': channel.trim().toLowerCase(),
      'confirm_email': confirmEmail.trim()
    };
    const res = await OsmiumApi.send('/api/auth/reset-password/send-code', http.RequestMethod.POST,
      JSON.stringify(payload), null);
    return OsmiumApi.codeOutcome(res, '验证码发送失败，请稍后重试');
  }

  static async confirmResetPassword(recoveryToken: string, channel: string, confirmEmail: string,
    code: string, newPassword: string): Promise<ActionResult> {
    const payload: Record<string, string> = {
      'recovery_token': recoveryToken.trim(),
      'channel': channel.trim().toLowerCase(),
      'confirm_email': confirmEmail.trim(),
      'code': code.trim(),
      'new_password': newPassword
    };
    const res = await OsmiumApi.send('/api/auth/reset-password/confirm', http.RequestMethod.POST,
      JSON.stringify(payload), null);
    if (!res.reachable) {
      return ActionResult.failure(res.error.length > 0 ? res.error : '网络不可用');
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      return ActionResult.failure('服务器返回异常');
    }
    if (envelope.ok === true && OsmiumApi.serverCode(envelope) === 0) {
      return ActionResult.success();
    }
    return ActionResult.failure(OsmiumApi.errorMessage(envelope, res.code, '密码重置失败，请稍后重试'));
  }

  static async startRecoveryLoginSendCode(recoveryToken: string, confirmEmail: string): Promise<CodeOutcome> {
    const payload: Record<string, string> = {
      'recovery_token': recoveryToken.trim(),
      'confirm_email': confirmEmail.trim()
    };
    const res = await OsmiumApi.send('/api/auth/recovery-login/send-code', http.RequestMethod.POST,
      JSON.stringify(payload), null);
    return OsmiumApi.codeOutcome(res, '验证码发送失败，请稍后重试');
  }

  static async confirmRecoveryLogin(recoveryToken: string, confirmEmail: string, code: string,
    deviceId: string, deviceName: string, osVersion: string, deviceSecret: string): Promise<LoginOutcome> {
    const payload: Record<string, string> = {
      'recovery_token': recoveryToken.trim(),
      'confirm_email': confirmEmail.trim(),
      'code': code.trim(),
      'device_id': deviceId,
      'device_name': deviceName,
      'os_version': osVersion,
      'device_secret': deviceSecret
    };
    return OsmiumApi.loginFamily('/api/auth/recovery-login/confirm', payload, confirmEmail.trim(), '登录失败，请稍后重试');
  }

  static async fetchLoginKeys(session: AccountSession): Promise<LoginKeyListOutcome> {
    const outcome = new LoginKeyListOutcome();
    const res = await OsmiumApi.authedSend('/api/account/login-keys', http.RequestMethod.GET, '', session);
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '网络不可用';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '服务器返回异常';
      return outcome;
    }
    if (envelope.ok !== true || envelope.data === undefined) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, '无法获取登录密钥');
      return outcome;
    }
    const data = envelope.data as Record<string, Object>;
    const rawMax = data['max_keys'];
    if (typeof rawMax === 'number') {
      outcome.maxKeys = rawMax;
    }
    const rawKeys = data['keys'];
    if (rawKeys !== undefined && Array.isArray(rawKeys)) {
      const items = rawKeys as Object[];
      for (let i = 0; i < items.length; i++) {
        const raw = items[i] as LoginKeyJson;
        const key = new LoginKeyItem();
        key.id = raw.id ?? '';
        key.name = raw.name ?? '';
        key.prefix = raw.key_prefix ?? raw.keyPrefix ?? '';
        key.createdAt = raw.created_at ?? raw.createdAt ?? 0;
        key.lastUsedAt = raw.last_used_at ?? raw.lastUsedAt ?? 0;
        outcome.keys.push(key);
      }
    }
    outcome.ok = true;
    return outcome;
  }

  static async sendLoginKeyCode(session: AccountSession, confirmEmail: string): Promise<CodeOutcome> {
    const payload: Record<string, string> = { 'confirm_email': confirmEmail.trim() };
    const res = await OsmiumApi.authedSend('/api/account/login-keys/send-code', http.RequestMethod.POST,
      JSON.stringify(payload), session);
    return OsmiumApi.codeOutcome(res, '验证码发送失败，请稍后重试');
  }

  static async createLoginKey(session: AccountSession, code: string, name: string): Promise<LoginKeyCreateOutcome> {
    const outcome = new LoginKeyCreateOutcome();
    const payload: Record<string, string> = {
      'code': code.trim(),
      'name': name.trim()
    };
    const res = await OsmiumApi.authedSend('/api/account/login-keys/create', http.RequestMethod.POST,
      JSON.stringify(payload), session);
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '网络不可用';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '服务器返回异常';
      return outcome;
    }
    if (envelope.ok !== true || OsmiumApi.serverCode(envelope) !== 0 || envelope.data === undefined) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, '无法创建登录密钥');
      return outcome;
    }
    const data = envelope.data as LoginKeyCreateJson;
    outcome.id = data.id ?? '';
    outcome.name = data.name ?? name;
    outcome.prefix = data.key_prefix ?? '';
    outcome.loginKey = data.login_key ?? '';
    outcome.ok = outcome.loginKey.length > 0;
    if (!outcome.ok) {
      outcome.message = '无法创建登录密钥';
    }
    return outcome;
  }

  static async deleteLoginKey(session: AccountSession, id: string): Promise<ActionResult> {
    const payload: Record<string, string> = { 'id': id.trim() };
    return OsmiumApi.action('/api/account/login-keys/delete', payload, session, '无法删除登录密钥');
  }

  // ---- Third-party OAuth (real endpoints, ported from Android) -------------

  private static resolveOAuthUrl(raw: string): string {
    const url = raw.trim();
    if (url.length === 0) {
      return '';
    }
    if (url.indexOf('https://') === 0 || url.indexOf('http://') === 0) {
      return url;
    }
    if (url.indexOf('/') === 0) {
      return BASE_URL + url;
    }
    return BASE_URL + '/' + url;
  }

  private static oauthStartOutcome(res: HttpOutcome, fallback: string): OAuthStartOutcome {
    const outcome = new OAuthStartOutcome();
    outcome.httpStatus = res.reachable ? res.code : 0;
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '网络不可用';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '服务器返回异常';
      return outcome;
    }
    if (envelope.ok !== true || OsmiumApi.serverCode(envelope) !== 0 || envelope.data === undefined) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, fallback);
      return outcome;
    }
    outcome.data = OAuthStartData.fromJson(envelope.data as OAuthStartJson);
    outcome.ok = true;
    return outcome;
  }

  /** Which external providers are enabled for sign-in / linking. */
  static async fetchOAuthProviders(): Promise<OAuthProvidersOutcome> {
    const outcome = new OAuthProvidersOutcome();
    const res = await OsmiumApi.request(
      BASE_URL + '/api/auth/oauth/providers?platform=android',
      http.RequestMethod.GET,
      '',
      OsmiumApi.baseHeaders()
    );
    outcome.httpStatus = res.reachable ? res.code : 0;
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '无法连接到账号服务，请检查网络后重试';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '服务器返回异常';
      return outcome;
    }
    if (envelope.ok !== true || OsmiumApi.serverCode(envelope) !== 0 || envelope.data === undefined) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, '无法连接到账号服务，请检查网络后重试');
      return outcome;
    }
    outcome.providers = OAuthProvidersData.fromJson(envelope.data as OAuthProvidersJson);
    outcome.ok = true;
    return outcome;
  }

  /** Begin a browser-based OAuth sign-in flow. */
  static async startOAuthLogin(provider: string, deviceId: string, deviceName: string,
    osVersion: string, deviceSecret: string): Promise<OAuthStartOutcome> {
    const payload: Record<string, string> = {
      'provider': provider.trim().toLowerCase(),
      'platform': 'android',
      'device_id': deviceId,
      'device_name': deviceName,
      'os_version': osVersion,
      'device_secret': deviceSecret
    };
    const res = await OsmiumApi.send('/api/auth/oauth/start', http.RequestMethod.POST,
      JSON.stringify(payload), null);
    return OsmiumApi.oauthStartOutcome(res, '发起登录失败，请重试');
  }

  /**
   * Poll an in-progress OAuth login or bind. A network failure reports
   * httpStatus 0 so callers keep polling; any HTTP/server error reports a
   * positive httpStatus so callers stop and show the message.
   */
  static async pollOAuthStatus(pollUrl: string, pollSecret: string): Promise<OAuthStatusOutcome> {
    const outcome = new OAuthStatusOutcome();
    const url = OsmiumApi.resolveOAuthUrl(pollUrl);
    if (url.length === 0) {
      outcome.message = '授权未完成，请重试';
      outcome.httpStatus = 400;
      return outcome;
    }
    const headers = OsmiumApi.baseHeaders();
    headers['X-OAuth-Secret'] = pollSecret;
    const res = await OsmiumApi.request(url, http.RequestMethod.GET, '', headers);
    outcome.httpStatus = res.reachable ? res.code : 0;
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '网络连接中断';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '服务器返回异常';
      return outcome;
    }
    if (envelope.ok !== true || OsmiumApi.serverCode(envelope) !== 0 || envelope.data === undefined) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, '授权未完成，请重试');
      return outcome;
    }
    outcome.data = OAuthStatusData.fromJson(envelope.data as OAuthStatusJson);
    outcome.ok = true;
    return outcome;
  }

  /** Best-effort cancellation of a pending OAuth flow; never throws. */
  static async cancelOAuthLogin(state: string, pollSecret: string): Promise<void> {
    try {
      const headers = OsmiumApi.baseHeaders();
      headers['X-OAuth-Secret'] = pollSecret;
      const payload: Record<string, string> = { 'state': state };
      await OsmiumApi.request(BASE_URL + '/api/auth/oauth/cancel', http.RequestMethod.POST,
        JSON.stringify(payload), headers);
    } catch (e) {
      // Cancellation is best-effort; local flow state is already cleared.
    }
  }

  /** Provider availability and current bindings for the signed-in account. */
  static async fetchOAuthBindings(session: AccountSession): Promise<OAuthBindingsOutcome> {
    const outcome = new OAuthBindingsOutcome();
    if (session.isDemo || session.ltoken.length === 0) {
      outcome.message = '登录状态已过期，请重新登录';
      outcome.httpStatus = 401;
      return outcome;
    }
    const res = await OsmiumApi.authedSend('/api/account/oauth/bindings?platform=android',
      http.RequestMethod.GET, '', session);
    outcome.httpStatus = res.reachable ? res.code : 0;
    if (!res.reachable) {
      outcome.message = res.error.length > 0 ? res.error : '无法连接到账号服务，请检查网络后重试';
      return outcome;
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      outcome.message = '服务器返回异常';
      return outcome;
    }
    if (envelope.ok !== true || OsmiumApi.serverCode(envelope) !== 0 || envelope.data === undefined) {
      outcome.message = OsmiumApi.errorMessage(envelope, res.code, '无法获取第三方账号绑定信息');
      return outcome;
    }
    outcome.bindings = OAuthBindingsData.fromJson(envelope.data as OAuthBindingsJson);
    outcome.ok = true;
    return outcome;
  }

  /** Begin linking an external provider to the signed-in account. */
  static async startOAuthBind(session: AccountSession, provider: string): Promise<OAuthStartOutcome> {
    if (session.isDemo || session.ltoken.length === 0) {
      const outcome = new OAuthStartOutcome();
      outcome.message = '登录状态已过期，请重新登录';
      outcome.httpStatus = 401;
      return outcome;
    }
    const payload: Record<string, string> = {
      'provider': provider.trim().toLowerCase(),
      'platform': 'android'
    };
    const res = await OsmiumApi.authedSend('/api/account/oauth/bind/start', http.RequestMethod.POST,
      JSON.stringify(payload), session);
    return OsmiumApi.oauthStartOutcome(res, '发起绑定失败，请重试');
  }

  /** Remove an external provider link from the signed-in account. */
  static async unbindOAuthProvider(session: AccountSession, provider: string): Promise<ActionResult> {
    if (session.isDemo || session.ltoken.length === 0) {
      return ActionResult.failure('登录状态已过期，请重新登录');
    }
    const payload: Record<string, string> = { 'provider': provider.trim().toLowerCase() };
    const res = await OsmiumApi.authedSend('/api/account/oauth/unbind', http.RequestMethod.POST,
      JSON.stringify(payload), session);
    if (!res.reachable) {
      return ActionResult.failure(res.error.length > 0 ? res.error : '网络不可用');
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      return ActionResult.failure('服务器返回异常');
    }
    if (envelope.ok !== true || OsmiumApi.serverCode(envelope) !== 0) {
      return ActionResult.failure(OsmiumApi.errorMessage(envelope, res.code, '解除绑定失败'));
    }
    return ActionResult.success();
  }

  static async logout(session: AccountSession, revokeStoken: boolean, deviceId: string): Promise<ActionResult> {
    if (session.isDemo) {
      return ActionResult.success();
    }
    const payload: Record<string, string> = {
      'revoke_stoken': revokeStoken ? 'true' : 'false',
      'device_id': deviceId
    };
    const res = await OsmiumApi.send('/api/auth/logout', http.RequestMethod.POST, JSON.stringify(payload), session);
    if (!res.reachable) {
      return ActionResult.success();
    }
    return ActionResult.success();
  }

  private static async action(path: string, payload: Record<string, string>,
    session: AccountSession, fallback: string): Promise<ActionResult> {
    const res = await OsmiumApi.authedSend(path, http.RequestMethod.POST, JSON.stringify(payload), session);
    if (!res.reachable) {
      return ActionResult.failure(res.error.length > 0 ? res.error : '网络不可用');
    }
    const envelope = OsmiumApi.envelope(res.body);
    if (envelope === null) {
      return ActionResult.failure('服务器返回异常');
    }
    if (envelope.ok !== true || OsmiumApi.serverCode(envelope) !== 0) {
      return ActionResult.failure(OsmiumApi.errorMessage(envelope, res.code, fallback));
    }
    return ActionResult.success();
  }
}
