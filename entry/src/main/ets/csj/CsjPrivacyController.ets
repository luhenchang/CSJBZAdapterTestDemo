import { CSJCustomPrivacyController } from '@csj/openadsdk';
import { CsjInitParam } from './CsjInitParam';

/**
 * 把配置页上的隐私开关映射到穿山甲 CSJCustomPrivacyController。
 * 经纬度按 [longitude, latitude] 传给 getTTLocation，与自定义 Adapter 的读取顺序一致。
 */
export class CsjPrivacyController extends CSJCustomPrivacyController {
  private readonly canUseOaid: boolean;
  private readonly devOaid: string;
  private readonly canUseLocation: boolean;
  private readonly location: number[] | undefined;
  private readonly canUseWifi: boolean;
  private readonly macAddress: string;

  constructor(param: CsjInitParam) {
    super();
    this.canUseOaid = param.canUseOaid;
    this.devOaid = param.devOaid;
    this.canUseLocation = param.canUseLocation;
    this.canUseWifi = param.canUseWifi;
    this.macAddress = param.macAddress;
    this.location = [1]//CsjPrivacyController.parseLocation(param.longitude, param.latitude);
  }

  override isCanUseAppTrackingConsent(): boolean {
    return this.canUseOaid;
  }

  override getDevOaid(): string | undefined {
    if (this.devOaid.length === 0) {
      return undefined;
    }
    return this.devOaid;
  }

  override isCanUseLocation(): boolean {
    return this.canUseLocation;
  }

  override getTTLocation(): number[] | undefined {
    return this.location;
  }

  override isCanUseWifiState(): boolean {
    return this.canUseWifi;
  }

  override getMacAddress(): string | undefined {
    if (this.macAddress.length === 0) {
      return undefined;
    }
    return this.macAddress;
  }

  private static parseLocation(longitudeText: string, latitudeText: string): number[] | undefined {
    if (longitudeText.length === 0 || latitudeText.length === 0) {
      return undefined;
    }
    const longitude = Number(longitudeText);
    const latitude = Number(latitudeText);
    if (Number.isNaN(longitude) || Number.isNaN(latitude)) {
      return undefined;
    }
    return [longitude, latitude];
  }
}
