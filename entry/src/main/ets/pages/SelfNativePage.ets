import { CSJArrayList, CSJFeedAd, CSJNativeAd } from '@csj/openadsdk';
import { CsjNative } from '../csj/CsjNative';
import { DemoSession } from './DemoSession';
import { DemoButton, DemoField, DemoLog, DemoTheme, appendDemoLog, demoHeader } from './DemoUi';

interface SelfNativeAdItem {
  id: number;
  isBeiziChannel: boolean;
  ad: CSJNativeAd;
  title: string;
  description: string;
  buttonText: string;
  imageUrl: string;
}

@Entry
@Component
struct SelfNativePage {
  @State codeId: string = DemoSession.param.selfNativeCodeId;
  @State busy: boolean = false;
  @State logText: string = '使用自渲染广告位。图片区域和广告组件用约束布局对齐。';
  @State adItems: SelfNativeAdItem[] = [];
  private nextItemId: number = 0;

  aboutToDisappear(): void {
    this.destroyNativeAds();
  }

  build() {
    Column() {
      demoHeader('自渲染')
      Scroll() {
        Column() {
          DemoField({ label: '自渲染广告位', value: $codeId, placeholder: '104969423' })
          DemoButton({
            text: this.busy ? '正在请求' : '加载自渲染',
            allowTap: !this.busy,
            onTap: (): void => {
              this.loadSelf();
            }
          })
          ForEach(this.adItems, (item: SelfNativeAdItem) => {
            this.adCard(item)
          }, (item: SelfNativeAdItem) => item.id.toString())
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

  @Builder
  adCard(item: SelfNativeAdItem) {
    Column() {
      RelativeContainer() {
        if (item.imageUrl.length > 0) {
          Image(item.imageUrl)
            .objectFit(ImageFit.Cover)
            .id(this.nativeId(item.id, 'image'))
            .alignRules({
              top: { anchor: '__container__', align: VerticalAlign.Top },
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
              right: { anchor: '__container__', align: HorizontalAlign.End }
            })
        }
        // 仅贝智自渲染需要挂载广告组件。
        if (item.isBeiziChannel) {
          NodeContainer(item.ad.getAdComponent())
            .alignRules({
              top: { anchor: '__container__', align: VerticalAlign.Top },
              bottom: { anchor: '__container__', align: VerticalAlign.Bottom },
              left: { anchor: '__container__', align: HorizontalAlign.Start },
              right: { anchor: '__container__', align: HorizontalAlign.End }
            })
        }
        Text('关闭')
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#66000000')
          .borderRadius(4)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .margin({ top: 8, right: 8 })
          .id(this.nativeId(item.id, 'close'))
          .zIndex(1)
          .alignRules({
            top: { anchor: '__container__', align: VerticalAlign.Top },
            right: { anchor: '__container__', align: HorizontalAlign.End }
          })
          .onClick(() => {
            item.ad.destroy();
            this.adItems = this.adItems.filter((current: SelfNativeAdItem) => current.id !== item.id);
          })
      }
      .width('100%')
      .height(180)
      .clip(true)

      Text(item.title)
        .fontSize(16)
        .fontColor(DemoTheme.TEXT_PRIMARY)
        .width('100%')
        .margin({ top: 10 })
        .id(this.nativeId(item.id, 'title'))
      Text(item.description)
        .fontSize(13)
        .fontColor(DemoTheme.TEXT_SECONDARY)
        .width('100%')
        .margin({ top: 6 })
        .id(this.nativeId(item.id, 'desc'))
      Text(item.buttonText.length > 0 ? item.buttonText : '查看详情')
        .fontSize(14)
        .fontColor('#FFFFFF')
        .backgroundColor('#F97316')
        .borderRadius(8)
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .margin({ top: 8 })
        .id(this.nativeId(item.id, 'btn'))
    }
    .id(this.nativeId(item.id, 'root'))
    .width('100%')
    .padding(12)
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(DemoTheme.CARD_BG)
    .borderRadius(18)
    .border(DemoTheme.raisedBorder())
    .shadow(DemoTheme.raisedShadow())
    .onAppear(() => {
      this.bindSelfNative(item);
    })
  }

  private loadSelf(): void {
    this.logText = '';
    DemoSession.param.selfNativeCodeId = this.codeId.trim();
    this.busy = true;
    this.destroyNativeAds();
    CsjNative.loadNative(this.codeId.trim(), (text: string, done: boolean) => {
      this.logText = appendDemoLog(this.logText, text);
      if (done) {
        this.busy = false;
      }
    }, (ad: CSJFeedAd) => {
      const itemId = this.nextItemId++;
      if (ad.isExpressAd()) {
        this.logText = appendDemoLog(this.logText, 'onFeedAdLoad: 该广告位返回的是模板素材，请到原生模板页面请求');
        this.busy = false;
        ad.destroy();
        return;
      }
      ad.setAdInteractionListener({
        onAdClicked: (_item: CSJNativeAd): void => {
          this.logText = appendDemoLog(this.logText, 'onAdClicked: 自渲染点击');
        },
        onAdCreativeClick: (_item: CSJNativeAd): void => {
          this.logText = appendDemoLog(this.logText, 'onAdCreativeClick: 自渲染点击');
        },
        onAdShow: (_item: CSJNativeAd): void => {
          this.logText = appendDemoLog(this.logText, 'onAdShow: 自渲染曝光');
        }
      });

      const item: SelfNativeAdItem = {
        id: itemId,
        isBeiziChannel: this.isBeiziAd(ad),
        ad: ad,
        title: ad.getTitle(),
        description: ad.getDescription(),
        buttonText: ad.getButtonText(),
        imageUrl: this.firstImage(ad)
      };
      this.adItems = [...this.adItems, item];
      this.busy = false;
    });
  }
  //如果穿山甲不需要，就增加这个
  private isBeiziAd(ad: CSJFeedAd): boolean {
    const isBeiziChannel = ad.getMediaExtraInfo().get('isBeiziChannel')
    return typeof isBeiziChannel === 'boolean' && isBeiziChannel
  }
  private firstImage(ad: CSJFeedAd): string {
    const images = ad.getImageList();
    if (images === undefined || images.length === 0) {
      return '';
    }
    return images[0].getImageUrl();
  }

  private bindSelfNative(item: SelfNativeAdItem): void {
    if (item.ad.isExpressAd()) {
      return;
    }
    const rootId = this.nativeId(item.id, 'root');
    const clicks = new CSJArrayList<string>();
    clicks.addAdId(rootId);
    clicks.addAdId(this.nativeId(item.id, 'title'));
    clicks.addAdId(this.nativeId(item.id, 'desc'));
    clicks.addAdId(this.nativeId(item.id, 'image'));
    const creative = new CSJArrayList<string>();
    creative.addAdId(this.nativeId(item.id, 'btn'));
    item.ad.registerViewForInteraction(rootId, this.getUIContext(), clicks, creative);
  }

  private nativeId(itemId: number, component: string): string {
    return `csj_native_${itemId}_${component}`;
  }

  private destroyNativeAds(): void {
    for (const item of this.adItems) {
      item.ad.destroy();
    }
    this.adItems = [];
  }
}
