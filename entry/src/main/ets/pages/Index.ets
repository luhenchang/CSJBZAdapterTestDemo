import { router } from '@kit.ArkUI';
import { DemoTheme, DemoTone } from './DemoUi';
import { DemoSession } from './DemoSession';

@Entry
@Component
struct Index {
  @State statusText: string = DemoSession.statusText;
  @State topInset: number = 36;

  aboutToAppear(): void {
    this.updateInset();
  }

  onPageShow(): void {
    this.statusText = DemoSession.statusText;
    this.updateInset();
  }

  private updateInset(): void {
  }

  build() {
    Column() {
      Column() {
        Text('穿山甲聚合')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(DemoTheme.ACCENT)
          .width('100%')
        Text('广告调试台')
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .fontColor(DemoTheme.INK)
          .margin({ top: 4 })
          .width('100%')
        Text('初始化、开屏、插屏、原生、自渲染、激励，各自一页。')
          .fontSize(14)
          .fontColor(DemoTheme.MUTED)
          .lineHeight(22)
          .margin({ top: 8 })
          .width('100%')
        Text(this.statusText)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.statusInk())
          .padding({ left: 12, right: 12, top: 7, bottom: 7 })
          .margin({ top: 16 })
          .backgroundColor(this.statusFill())
          .borderRadius(20)
          .border(DemoTheme.raisedBorder())
          .shadow({ radius: 8, color: '#24244668', offsetX: 0, offsetY: 3 })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: this.topInset + 12, bottom: 22 })
      .alignItems(HorizontalAlign.Start)
      .linearGradient({
        angle: 180,
        colors: [['#FFFFFF', 0], ['#F7F9FC', 0.62], [DemoTheme.PAGE_BG, 1]]
      })
      .shadow({ radius: 20, color: '#1A244668', offsetX: 0, offsetY: 8 })
      .zIndex(1)
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP])

      Scroll() {
        Column() {
          this.entry('01', '初始化', 'AppId、隐私和 SDK 启动', 'pages/InitPage', '#2A4FE0', '#E7EEFF', '#332A4FE0', '#6A94FF', '#1636B0', '#662A4FE0')
          this.entry('02', '开屏', '渲染成功后自动展示', 'pages/SplashPage', '#0369A1', '#E0F2FE', '#330369A1', '#38BDF8', '#075985', '#660369A1')
          this.entry('03', '插屏', '先加载，再单独展示', 'pages/FullPage', '#6D28D9', '#F3E8FF', '#336D28D9', '#A78BFA', '#4C1D95', '#666D28D9')
          this.entry('04', '原生模板', '模板素材渲染到页面', 'pages/NativePage', '#0F766E', '#D1FAE5', '#330F766E', '#2DD4BF', '#115E59', '#660F766E')
          this.entry('05', '自渲染', '图片、标题和按钮自己排', 'pages/SelfNativePage', '#C2410C', '#FFEDD5', '#33C2410C', '#FB923C', '#9A3412', '#66C2410C')
          this.entry('06', '激励视频', '加载成功后自动播放', 'pages/RewardPage', '#BE123C', '#FFE4E6', '#33BE123C', '#FB7185', '#9F1239', '#66BE123C')
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 18, bottom: 28 })
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(DemoTheme.PAGE_BG)
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }

  @Builder
  entry(index: string, title: string, desc: string, url: string, mark: string, wash: string, glow: string,
    light: string, deep: string, toneGlow: string) {
    Row() {
      Text(index)
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor(mark)
        .width(40)
        .height(40)
        .textAlign(TextAlign.Center)
        .borderRadius(14)
        .backgroundColor(wash)
        .shadow({ radius: 8, color: glow, offsetX: 0, offsetY: 3 })
      Column() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(DemoTheme.INK)
          .width('100%')
        Text(desc)
          .fontSize(13)
          .fontColor(DemoTheme.MUTED)
          .margin({ top: 3 })
          .width('100%')
      }
      .layoutWeight(1)
      .margin({ left: 12 })
      .alignItems(HorizontalAlign.Start)
      Text('›')
        .fontSize(22)
        .fontColor('#8B9BB0')
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 14, bottom: 14 })
    .margin({ bottom: 12 })
    .borderRadius(18)
    .border(DemoTheme.raisedBorder())
    .shadow(DemoTheme.raisedShadow())
    .linearGradient({
      angle: 180,
      colors: [['#FFFFFF', 0], ['#F7F9FC', 1]]
    })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      DemoTone.use(mark, light, deep, toneGlow);
      router.pushUrl({ url: url }).catch(() => {
      });
    })
  }

  private statusFill(): string {
    if (DemoSession.ready) {
      return DemoTheme.CHIP_OK_BG;
    }
    if (this.statusText.indexOf('失败') >= 0) {
      return DemoTheme.CHIP_BAD_BG;
    }
    return DemoTheme.CHIP_WAIT_BG;
  }

  private statusInk(): string {
    if (DemoSession.ready) {
      return DemoTheme.CHIP_OK_INK;
    }
    if (this.statusText.indexOf('失败') >= 0) {
      return DemoTheme.CHIP_BAD_INK;
    }
    return DemoTheme.CHIP_WAIT_INK;
  }
}
