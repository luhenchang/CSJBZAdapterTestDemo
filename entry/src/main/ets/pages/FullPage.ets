import { window } from '@kit.ArkUI';
import { CSJFullAd } from '@csj/openadsdk';
import { CsjHost } from '../csj/CsjSdk';
import { CsjInterstitial } from '../csj/CsjInterstitial';
import { DemoSession } from './DemoSession';
import { DemoButton, DemoField, DemoLog, DemoTheme, appendDemoLog, demoHeader } from './DemoUi';

@Entry
@Component
struct FullPage {
  @State codeId: string = DemoSession.param.fullCodeId;
  @State busy: boolean = false;
  @State canShow: boolean = false;
  @State logText: string = '先加载插屏，加载成功后再点展示。';
  private fullAd: CSJFullAd | undefined = undefined;

  build() {
    Column() {
      demoHeader('插屏')
      Scroll() {
        Column() {
          DemoField({ label: '插屏广告位', value: $codeId, placeholder: '104969603' })
          DemoButton({
            text: this.busy ? '正在请求' : '加载插屏',
            allowTap: !this.busy,
            onTap: (): void => {
              this.loadFull();
            }
          })
          DemoButton({
            text: '展示插屏',
            allowTap: this.canShow,
            onTap: (): void => {
              this.showFull();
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

  private loadFull(): void {
    this.logText = '';
    const windowStage: window.WindowStage | undefined = CsjHost.windowStage;
    if (windowStage === undefined) {
      this.logText = appendDemoLog(this.logText, '窗口尚未创建');
      return;
    }
    DemoSession.param.fullCodeId = this.codeId.trim();
    this.busy = true;
    this.canShow = false;
    this.fullAd = undefined;
    CsjInterstitial.loadFull(this.codeId.trim(), (text: string, done: boolean) => {
      this.logText = appendDemoLog(this.logText, text);
      if (done) {
        this.busy = false;
      }
    }, (ad: CSJFullAd) => {
      this.fullAd = ad;
      this.canShow = true;
    });
  }

  private showFull(): void {
    const ad = this.fullAd;
    const windowStage: window.WindowStage | undefined = CsjHost.windowStage;
    if (ad === undefined || windowStage === undefined) {
      this.logText = appendDemoLog(this.logText, '请先加载插屏');
      return;
    }
    CsjInterstitial.showFull(ad, windowStage, (text: string, done: boolean) => {
      this.logText = appendDemoLog(this.logText, text);
      if (text.indexOf('关闭') >= 0) {
        this.canShow = false;
        this.fullAd = undefined;
      }
      if (done) {
        this.busy = false;
      }
    });
  }
}
