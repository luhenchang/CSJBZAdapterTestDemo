/**
 * 穿山甲配置页上的初始化参数。
 * useMediation 只能在首次 init 时生效，之后修改需要重启应用。
 */
export class CsjInitParam {
  appId: string = '5941248';
  appName: string = '鸿蒙适配器测试';
  useMediation: boolean = true;
  debug: boolean = true;
  allowShowNotify: boolean = true;
  privacyAgreed: boolean = true;
  canUseOaid: boolean = true;
  devOaid: string = '';
  canUseLocation: boolean = false;
  longitude: string = '';
  latitude: string = '';
  canUseWifi: boolean = true;
  macAddress: string = '';
  segmentUserId: string = '';
  segmentChannel: string = '';
  segmentSubChannel: string = '';
  segmentAge: string = '';
  /** 0 表示不传；1 男；2 女 */
  segmentGender: number = 0;
  /** 开屏1 */
  splashCodeId: string = '104968395';
  /** 插屏 */
  fullCodeId: string = '104969603';
  /** 激励 */
  rewardCodeId: string = '104968707';
  /** 原生1，模板 */
  nativeCodeId: string = '104967784';
  /** 自渲染 */
  selfNativeCodeId: string = '104969423';
}
