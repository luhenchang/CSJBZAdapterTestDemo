import { window } from '@kit.ArkUI';
import {
  CSJAdSdk,
  CSJFullAd,
  FullAdInteractionListener,
  FullAdLoadListener
} from '@csj/openadsdk';
import { AdLog, buildAdSlot, prepareAdRequest } from './CsjAdCommon';

/** 插屏广告加载、展示和交互回调。 */
export class CsjInterstitial {
  private static fullAd: CSJFullAd | undefined = undefined;

  /** 只加载。展示由页面上的「展示」按钮触发。 */
  static loadFull(codeId: string, onLog: AdLog, onReady: (ad: CSJFullAd) => void): void {
    if (!prepareAdRequest(codeId, '插屏', onLog)) {
      return;
    }
    let delivered = false;
    const deliver = (ad: CSJFullAd, callbackName: string): void => {
      if (delivered) {
        return;
      }
      delivered = true;
      CsjInterstitial.fullAd = ad;
      onLog(`${callbackName}: 插屏加载成功，可以展示`, true);
      onReady(ad);
    };
    const listener: FullAdLoadListener = {
      onAdLoaded: (ad: CSJFullAd): void => {
        deliver(ad, 'onAdLoaded');
      },
      onAdCached: (ad: CSJFullAd): void => {
        deliver(ad, 'onAdCached');
      },
      onError: (code: number, message: string): void => {
        onLog(`onError: 插屏加载失败 code=${code} ${message}`, true);
      }
    };
    CSJAdSdk.getAdCreator().loadFullAd(buildAdSlot(codeId, 0), listener);
    onLog(`正在请求插屏 ${codeId}`, false);
  }

  static showFull(ad: CSJFullAd, windowStage: window.WindowStage, onLog: AdLog): void {
    ad.setInteractionListener(CsjInterstitial.fullListener(onLog));
    onLog('开始展示插屏', false);
    ad.showFullAd(windowStage);
  }

  private static fullListener(onLog: AdLog): FullAdInteractionListener {
    return {
      onShow: (): void => {
        onLog('onShow: 插屏曝光', false);
      },
      onSkip: (): void => {
        onLog('onSkip: 插屏跳过', false);
      },
      onClick: (): void => {
        onLog('onClick: 插屏点击', false);
      },
      onClose: (): void => {
        onLog('onClose: 插屏关闭', true);
      },
      onComplete: (): void => {
        onLog('onComplete: 插屏播放完成', false);
      }
    };
  }
}
