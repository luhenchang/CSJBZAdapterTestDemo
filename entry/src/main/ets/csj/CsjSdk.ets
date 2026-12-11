import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import {
  CSJAdSdk,
  MediationConfigBuilder,
  MediationUserInfoForSegmentBuilder,
  SDKConfigBuilder,
  StartResult
} from '@csj/openadsdk';
import { CsjInitParam } from './CsjInitParam';
import { CsjPrivacyController } from './CsjPrivacyController';

const USER_GRANT_PERMISSIONS: Array<Permissions> = [
  'ohos.permission.APP_TRACKING_CONSENT',
  'ohos.permission.APPROXIMATELY_LOCATION',
  'ohos.permission.LOCATION',
  'ohos.permission.GET_WIFI_INFO'
];

/**
 * 持有 UIAbility 上下文。穿山甲要求 init 传入 UIAbility 的 context。
 */
export class CsjHost {
  static abilityContext: common.UIAbilityContext | undefined = undefined;
  static windowStage: window.WindowStage | undefined = undefined;
}


export class CsjStartReport {
  code: number = -1;
  message: string = '';
  ready: boolean = false;
  sdkVersion: string = '';
}

export class CsjSdk {
  static async requestPermissions(context: common.UIAbilityContext): Promise<string> {
    const atManager = abilityAccessCtrl.createAtManager();
    try {
      await atManager.requestPermissionsFromUser(context, USER_GRANT_PERMISSIONS);
    } catch (err) {
      const error = err as BusinessError;
      return `系统权限申请失败 code=${error.code} ${error.message}`;
    }
    try {
      CSJAdSdk.requestPermissionIfNeed(context);
    } catch (err) {
      const error = err as BusinessError;
      return `已发起系统授权。穿山甲权限接口返回 code=${error.code} ${error.message}`;
    }
    return '已发起 OAID、定位和 Wi-Fi 权限申请';
  }

  static async initAndStart(context: common.UIAbilityContext, param: CsjInitParam): Promise<CsjStartReport> {
    const report = new CsjStartReport();
    report.sdkVersion = CSJAdSdk.getSDKVersion();
    if (param.appId.length === 0) {
      report.message = 'AppId 不能为空';
      return report;
    }
    if (!param.privacyAgreed) {
      report.message = '请先确认已同意隐私政策，再启动 SDK';
      return report;
    }

    const segmentBuilder = new MediationUserInfoForSegmentBuilder();
    if (param.segmentUserId.length > 0) {
      segmentBuilder.userId(param.segmentUserId);
    }
    if (param.segmentChannel.length > 0) {
      segmentBuilder.channel(param.segmentChannel);
    }
    if (param.segmentSubChannel.length > 0) {
      segmentBuilder.subChannel(param.segmentSubChannel);
    }
    if (param.segmentAge.length > 0) {
      const age = Number(param.segmentAge);
      if (!Number.isNaN(age)) {
        segmentBuilder.age(age);
      }
    }
    if (param.segmentGender === 1 || param.segmentGender === 2) {
      segmentBuilder.gender(param.segmentGender);
    }

    const mediationConfig = new MediationConfigBuilder()
      .useMediation(true)
      .infoForSegment(segmentBuilder.build())
      .build();
    const sdkConfig = new SDKConfigBuilder()
      .appId(param.appId)
      .appName(param.appName)
      .allowShowNotify(param.allowShowNotify)
      .debug(true)
      .customController(new CsjPrivacyController(param))
      .setMediationConfig(mediationConfig)
      .build();

    CSJAdSdk.init(context, sdkConfig);
    const result: StartResult = await CSJAdSdk.start();
    report.code = result.code;
    report.message = result.msg;
    report.ready = CSJAdSdk.isSdkReady();
    report.sdkVersion = CSJAdSdk.getSDKVersion();
    return report;
  }
}
