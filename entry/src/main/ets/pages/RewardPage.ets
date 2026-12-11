import { window } from '@kit.ArkUI';
import { CSJRewardAd } from '@csj/openadsdk';
import { CsjHost } from '../csj/CsjSdk';
import { CsjReward } from '../csj/CsjReward';
import { DemoSession } from './DemoSession';
import { DemoButton, DemoField, DemoLog, DemoTheme, appendDemoLog, demoHeader } from './DemoUi';

@Entry
@Component
struct RewardPage {
  @State codeId: string = DemoSession.param.rewardCodeId;
  @State busy: boolean = false;
  @State logText: string = '加载成功后自动展示激励视频。';

  build() {
    Column() {
      demoHeader('激励视频')
      Scroll() {
        Column() {
          DemoField({ label: '激励视频广告位', value: $codeId, placeholder: '104968707' })
          DemoButton({
            text: this.busy ? '正在请求' : '加载并展示',
            allowTap: !this.busy,
            onTap: (): void => {
              this.loadReward();
            }
          })
          DemoLog({ text: this.logText })
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DemoTheme.PAGE_BG)
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  private loadReward(): void {
    this.logText = '';
    const windowStage: window.WindowStage | undefined = CsjHost.windowStage;
    if (windowStage === undefined) {
      this.logText = appendDemoLog(this.logText, '窗口尚未创建');
      return;
    }
    DemoSession.param.rewardCodeId = this.codeId.trim();
    this.busy = true;
    CsjReward.loadReward(this.codeId.trim(), (text: string, done: boolean) => {
      this.logText = appendDemoLog(this.logText, text);
      if (done) {
        this.busy = false;
      }
    }, (ad: CSJRewardAd) => {
      CsjReward.showReward(ad, windowStage, (text: string, done: boolean) => {
        this.logText = appendDemoLog(this.logText, text);
        if (done) {
          this.busy = false;
        }
      });
    });
  }
}
