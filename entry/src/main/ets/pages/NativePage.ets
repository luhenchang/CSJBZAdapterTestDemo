import { NodeController } from '@kit.ArkUI';
import { CSJFeedAd, CSJNativeAd } from '@csj/openadsdk';
import { GMBeiziNativeAdapter } from '@beizi/adapter_biz';
import { CsjNative } from '../csj/CsjNative';
import { DemoSession } from './DemoSession';
import { DemoButton, DemoField, DemoLog, DemoTheme, appendDemoLog, demoHeader } from './DemoUi';

interface NativeAdViewItem {
  id: number;
  controller: NodeController;
  height: number;
}

@Entry
@Component
struct NativePage {
  @State codeId: string = DemoSession.param.nativeCodeId;
  @State busy: boolean = false;
  @State logText: string = '使用模板广告位。加载成功后渲染到下方区域。';
  @State nativeItems: NativeAdViewItem[] = [];
  private feedAds: CSJFeedAd[] = [];
  private nextItemId: number = 0;

  aboutToDisappear(): void {
    this.destroyNativeAds();
  }

  build() {
    Column() {
      demoHeader('原生模板')
      Scroll() {
        Column() {
          DemoField({ label: '原生模板广告位', value: $codeId, placeholder: '104967784' })
          DemoButton({
            text: this.busy ? '正在请求' : '加载原生模板',
            allowTap: !this.busy,
            onTap: (): void => {
              this.loadNative();
            }
          })
          ForEach(this.nativeItems, (item: NativeAdViewItem) => {
            NodeContainer(item.controller)
              .width('100%')
              .height(item.height)
              .margin({ bottom: 12 })
              .backgroundColor(DemoTheme.CARD_BG)
              .borderRadius(18)
              .clip(true)
              .border(DemoTheme.raisedBorder())
              .shadow(DemoTheme.raisedShadow())
          }, (item: NativeAdViewItem) => item.id.toString())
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

  private loadNative(): void {
    this.logText = '';
    DemoSession.param.nativeCodeId = this.codeId.trim();
    this.busy = true;
    this.destroyNativeAds();
    const uiContext = this.getUIContext();
    CsjNative.loadNative(this.codeId.trim(), (text: string, done: boolean) => {
      this.logText = appendDemoLog(this.logText, text);
      if (done) {
        this.busy = false;
      }
    }, (ad: CSJFeedAd) => {
      const itemId = this.nextItemId++;
      if (!ad.isExpressAd()) {
        this.logText = appendDemoLog(this.logText, 'onFeedAdLoad: 该广告位返回的是自渲染素材，请到自渲染页面请求');
        this.busy = false;
        ad.destroy();
        return;
      }
      this.feedAds.push(ad);
      ad.setAdInteractionListener({
        onAdClicked: (_item: CSJNativeAd): void => {
          this.logText = appendDemoLog(this.logText, 'onAdClicked: 原生模板点击'+_item.getInteractionType());
        },
        onAdCreativeClick: (_item: CSJNativeAd): void => {
          this.logText = appendDemoLog(this.logText, 'onAdCreativeClick: 原生模板点击'+_item.getInteractionType());
        },
        onAdShow: (_item: CSJNativeAd): void => {
          this.logText = appendDemoLog(this.logText, 'onAdShow: 原生模板曝光');
        }
      });
      ad.setDislikeCallback({
        onShow: (): void => {
        },
        onSelected: (_position: number, _value: string, _enforce: boolean): void => {
          this.removeNativeItem(itemId);
          this.logText = appendDemoLog(this.logText, 'onSelected: 原生模板已关闭');
        },
        onCancel: (): void => {
        }
      });
      ad.setExpressRenderListener({
        onRenderSuccess: (_width: number, height: number, _isExpress: boolean): void => {
            const controller = ad.getAdComponent();
            if (controller === undefined) {
              this.logText = appendDemoLog(this.logText, `onRenderSuccess[${itemId}]: 广告组件为空`);
              this.busy = false;
              return;
            }
            GMBeiziNativeAdapter.bindNativeCloseCallback(controller, () => {
              this.removeNativeItem(itemId);
              this.logText = appendDemoLog(this.logText, `onDismiss[${itemId}]: 原生模板已关闭`);
            });
            const item: NativeAdViewItem = {
              id: itemId,
              controller: controller,
              height: height > 0 ? height : 200
            };
            this.nativeItems = [...this.nativeItems.filter((current: NativeAdViewItem) => current.id !== itemId), item];
            this.logText = appendDemoLog(this.logText, `onRenderSuccess[${itemId}]: 原生模板已测量完成`);
            this.busy = false;

        }
      });
      ad.render(uiContext);
      this.logText = appendDemoLog(this.logText, 'onAdShowing: 原生模板加载成功，正在渲染');
      this.busy = false;
    });
  }

  private removeNativeItem(itemId: number): void {
    this.nativeItems = this.nativeItems.filter((item: NativeAdViewItem) => item.id !== itemId);
  }

  private destroyNativeAds(): void {
    for (const ad of this.feedAds) {
      ad.destroy();
    }
    this.feedAds = [];
    this.nativeItems = [];
  }
}
