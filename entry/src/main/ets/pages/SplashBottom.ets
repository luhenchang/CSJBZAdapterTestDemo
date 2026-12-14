import { DemoTheme } from './DemoUi';

/** 开屏底部条。高度 100vp，由贝智开屏页贴在广告下方。 */
@Builder
export function SplashBottomBuilder(): void {
  Row() {
    Image($r('app.media.asnp_ad_logo'))
      .width(50)
      .height(50)
      .margin({ right: 20 })
    Text('倍孜网络')
      .fontSize(18)
      .fontColor(DemoTheme.TEXT_PRIMARY)
  }
  .alignItems(VerticalAlign.Center)
  .justifyContent(FlexAlign.Start)
  .backgroundColor(DemoTheme.CARD_BG)
  .padding(20)
  .width('100%')
  .height(100)
}
