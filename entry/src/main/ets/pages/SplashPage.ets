import { window } from '@kit.ArkUI';
import { CsjHost } from '../csj/CsjSdk';
import { CsjSplash } from '../csj/CsjSplash';
import { DemoSession } from './DemoSession';
import { DemoButton, DemoField, DemoLog, DemoTheme, appendDemoLog, demoHeader } from './DemoUi';

@Entry
@Component
struct SplashPage {
  @State codeId: string = DemoSession.param.splashCodeId;
  @State busy: boolean = false;
  @State logText: string = '渲染成功后会自动展示开屏，底部带 100vp 的品牌条。';

  build() {
    Column() {
      demoHeader('开屏')
      Scroll() {
        Column() {
          DemoField({ label: '开屏广告位', value: $codeId, placeholder: '104968395' })
          DemoButton({
            text: this.busy ? '正在请求' : '加载开屏',
            allowTap: !this.busy,
            onTap: (): void => {
              this.loadSplash();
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
  }

  private loadSplash(): void {
    this.logText = '';
    const windowStage: window.WindowStage | undefined = CsjHost.windowStage;
    if (windowStage === undefined) {
      this.logText = appendDemoLog(this.logText, '窗口尚未创建，无法展示开屏');
      return;
    }
    DemoSession.param.splashCodeId = this.codeId.trim();
    this.busy = true;
    CsjSplash.load(this.codeId.trim(), this.getUIContext(), windowStage, (text: string, done: boolean) => {
      this.logText = appendDemoLog(this.logText, text);
      if (done) {
        this.busy = false;
      }
    });
  }
}
