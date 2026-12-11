import { display } from '@kit.ArkUI';
import { ArrayList } from '@kit.ArkTS';
import { CSJAdSdk, CSJFeedAd, CSJFeedAdListener } from '@csj/openadsdk';
import { AdLog, buildAdSlot, prepareAdRequest } from './CsjAdCommon';

/** 原生模板和自渲染共用的素材加载入口。 */
export class CsjNative {
  static loadNative(codeId: string, onLog: AdLog, onAd: (ad: CSJFeedAd) => void): void {
    if (!prepareAdRequest(codeId, '原生', onLog)) {
      return;
    }
    const sizeWidth = CsjNative.screenWidth() - 24;
    const sizeHeight = 150;
    const listener: CSJFeedAdListener = {
      onFeedAdLoad: (ads: ArrayList<CSJFeedAd>): void => {
        if (ads.length === 0) {
          onLog('onFeedAdLoad: 原生无填充', true);
          return;
        }
        const total = ads.length;
        for (let index = 0; index < total; index++) {
          const ad: CSJFeedAd = ads[index];
          const position = index + 1;
          const adType = ad.isExpressAd() ? '原生模板' : '原生自渲染';
          onLog(`onFeedAdLoad[${position}/${total}]: ${adType}加载成功`, false);
          onAd(ad);
        }
      },
      onError: (code: number, message: string): void => {
        onLog(`onError: 原生加载失败 code=${code} ${message}`, true);
      }
    };
    CSJAdSdk.getAdCreator().loadFeedAd(buildAdSlot(codeId, sizeWidth, sizeHeight), listener);
    onLog(`正在请求原生 ${codeId}`, false);
  }

  private static screenWidth(): number {
    try {
      const screen = display.getDefaultDisplaySync();
      const density = screen.densityPixels > 0 ? screen.densityPixels : 1;
      return screen.width / density;
    } catch (_err) {
      return 360;
    }
  }
}
