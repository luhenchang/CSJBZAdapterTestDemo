import { window } from '@kit.ArkUI';
import {
  CSJAdSdk,
  CSJRewardAd,
  REWARD_AWARD_TYPE,
  RewardAdInteractionListener,
  RewardAdLoadListener
} from '@csj/openadsdk';
import { AdLog, buildAdSlot, prepareAdRequest } from './CsjAdCommon';

/** 激励视频加载、展示和奖励回调。 */
export class CsjReward {
  private static rewardAd: CSJRewardAd | undefined = undefined;

  /** 加载成功后由页面决定是否马上展示。 */
  static loadReward(codeId: string, onLog: AdLog, onReady: (ad: CSJRewardAd) => void): void {
    if (!prepareAdRequest(codeId, '激励视频', onLog)) {
      return;
    }
    let delivered = false;
    const deliver = (ad: CSJRewardAd, callbackName: string): void => {
      if (delivered) {
        return;
      }
      delivered = true;
      CsjReward.rewardAd = ad;
      onLog(`${callbackName}: 激励视频加载成功，可以展示`, true);
      onReady(ad);
    };
    const listener: RewardAdLoadListener = {
      onAdLoaded: (ad: CSJRewardAd): void => {
        deliver(ad, 'onAdLoaded');
      },
      onAdCached: (ad: CSJRewardAd): void => {
        deliver(ad, 'onAdCached');
      },
      onError: (code: number, message: string): void => {
        onLog(`onError: 激励视频加载失败 code=${code} ${message}`, true);
      }
    };
    CSJAdSdk.getAdCreator().loadRewardAd(buildAdSlot(codeId, 0), listener);
    onLog(`正在请求激励视频 ${codeId}`, false);
  }

  static showReward(ad: CSJRewardAd, windowStage: window.WindowStage, onLog: AdLog): void {
    ad.setInteractionListener(CsjReward.rewardListener(onLog));
    onLog('开始展示激励视频', false);
    ad.showRewardAd(windowStage);
  }

  private static rewardListener(onLog: AdLog): RewardAdInteractionListener {
    return {
      onShow: (): void => {
        onLog('onShow: 激励视频曝光', false);
      },
      onSkip: (): void => {
        onLog('onSkip: 激励视频跳过', false);
      },
      onClick: (): void => {
        onLog('onClick: 激励视频点击', false);
      },
      onClose: (): void => {
        onLog('onClose: 激励视频关闭', true);
      },
      onComplete: (): void => {
        onLog('onComplete: 激励视频播放完成', false);
      },
      onRewardArrived: (isVerify: boolean, _rewardType: REWARD_AWARD_TYPE, _extraInfo?: Object): void => {
        onLog(`onRewardArrived: 激励到达 verify=${isVerify}`, false);
      }
    };
  }
}
