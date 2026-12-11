import { display, window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import {
  AdSlotBuilder,
  CSJAdSdk,
  CSJSplashAd,
  CSJSplashAdCloseType,
  CSJSplashAdInteractionListener,
  CSJSplashAdLoadListener,
  CSJSplashAdLoadParam,
  MediationAdInfo
} from '@csj/openadsdk';
import { SplashBottomBuilder } from '../pages/SplashBottom';
import { buildBeiziMediaExtra } from './CsjAdCommon';

const SPLASH_TIMEOUT_MS = 3500;

/**
 * 聚合开屏。加载成功后直接 showSplashAd，贝智 Adapter 也走这条窗口展示路径。
 */
export class CsjSplash {
  private static currentAd: CSJSplashAd | undefined = undefined;

  static load(codeId: string, uiContext: UIContext, windowStage: window.WindowStage,
    onLog: (text: string, done: boolean) => void): void {
    if (!CSJAdSdk.isSdkReady()) {
      onLog('SDK 尚未启动，请先初始化并启动', true);
      return;
    }
    if (codeId.length === 0) {
      onLog('开屏广告位不能为空。聚合场景填写 1 开头的广告位 ID', true);
      return;
    }
    let adWidth = 0;
    let adHeight = 0;
    try {
      const screen = display.getDefaultDisplaySync();
      const density = screen.densityPixels > 0 ? screen.densityPixels : 1;
      adWidth = screen.width / density;
      adHeight = screen.height / density;
    } catch (err) {
      const error = err as BusinessError;
      onLog(`读取屏幕尺寸失败 code=${error.code} ${error.message}`, true);
      return;
    }
    const adSlot = new AdSlotBuilder()
      .setCodeId(codeId)
      .setAcceptSize(adWidth, adHeight-100)
      .setMediaExtra(buildBeiziMediaExtra())
      .build();
    const loadListener: CSJSplashAdLoadListener = {
      onAdLoaded: (splashAd: CSJSplashAd): void => {
        CsjSplash.currentAd = splashAd;
        splashAd.setInteractionListener(CsjSplash.interactionListener(splashAd, onLog));
        onLog(`onAdLoaded: 开屏加载成功，开始展示 ${adWidth}x${adHeight} vp`, true);
      },
      onError: (code: number, message: string): void => {
        onLog(`onError: 开屏加载失败 code=${code} ${message}`, true);
      },
      onRenderSuccess: (_splashAd: CSJSplashAd): void => {
        _splashAd?.showSplashAd(windowStage, wrapBuilder(SplashBottomBuilder))
        onLog('onRenderSuccess: 开屏渲染成功', false);
        _splashAd.getMediaExtraInfo()
      },
      onRenderFail: (code: number, message: string): void => {
        onLog(`onRenderFail: 开屏渲染失败 code=${code} ${message}`, true);
      }
    };
    const loadParam = new CSJSplashAdLoadParam(adSlot, loadListener, uiContext, SPLASH_TIMEOUT_MS);
    CSJAdSdk.getAdCreator().loadSplashAd(loadParam);
    onLog(`正在请求开屏 ${codeId}，超时 ${SPLASH_TIMEOUT_MS}ms`, false);
  }

  private static interactionListener(splashAd: CSJSplashAd,
    onLog: (text: string, done: boolean) => void): CSJSplashAdInteractionListener {
    const listener: CSJSplashAdInteractionListener = {
      onDidShow: (): void => {
        onLog(`onDidShow: 开屏曝光\n${CsjSplash.mediationText(splashAd)}`, false);
      },
      onDidClick: (): void => {
        onLog('onDidClick: 开屏点击', false);
        splashAd.getMediaExtraInfo()
      },
      onDidClose: (closeType: CSJSplashAdCloseType): void => {
        CsjSplash.currentAd = undefined;
        onLog(`onDidClose: 开屏关闭 closeType=${closeType.value}`, true);
      },
      onVideoDidPlayFinish: (): void => {
        onLog('onVideoDidPlayFinish: 开屏视频播放完成', false);
      },
      onVideoDidPlayFail: (code: number, message: string): void => {
        onLog(`onVideoDidPlayFail: 开屏视频播放失败 code=${code} ${message}`, false);
      }
    };
    return listener;
  }

  private static mediationText(splashAd: CSJSplashAd): string {
    const info = splashAd.getMediationAdInfo();
    if (info instanceof MediationAdInfo) {
      const shown = info.getShowEcpm();
      if (shown !== undefined) {
        return `adn=${shown.getAdnName()} rit=${shown.getAdnRitId()} ecpm=${shown.getEcpm()} type=${shown.getRitType()}`;
      }
    }
    return '暂无聚合展示信息';
  }
}
