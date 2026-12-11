import { CSJAdSdk, MediationConfigBuilder, SDKConfigBuilder } from '@csj/openadsdk';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { CsjHost, CsjSdk, CsjStartReport } from '../csj/CsjSdk';
import { DemoSession } from './DemoSession';
import { DemoButton, DemoField, DemoLog, DemoTheme, appendDemoLog, demoHeader } from './DemoUi';

@Entry
@Component
struct InitPage {
  @State appId: string = DemoSession.param.appId;
  @State appName: string = DemoSession.param.appName;
  @State privacyAgreed: boolean = DemoSession.param.privacyAgreed;
  @State permissionBusy: boolean = false;
  @State initBusy: boolean = false;
  @State logText: string = '确认隐私后点「初始化并启动」。';

  build() {
    Column() {
      demoHeader('初始化')
      Scroll() {
        Column() {
          DemoField({ label: 'AppId', value: $appId, placeholder: '5941248' })
          DemoField({ label: '应用名称', value: $appName, placeholder: '鸿蒙适配器测试' })
          Row() {
            Text('已同意隐私政策')
              .fontSize(15)
              .fontColor(DemoTheme.TEXT_PRIMARY)
              .layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.privacyAgreed })
              .onChange((checked: boolean) => {
                this.privacyAgreed = checked;
              })
          }
          .width('100%')
          .height(44)
          .margin({ bottom: 16 })

          DemoButton({
            text: this.permissionBusy ? '正在申请' : '申请权限',
            allowTap: !this.permissionBusy,
            onTap: (): void => {
              this.requestPermissions();
            }
          })
          DemoButton({
            text: this.initBusy ? '正在启动' : '初始化并启动',
            allowTap: !this.initBusy,
            onTap: (): void => {
              this.startSdk();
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

  private saveParam(): void {
    DemoSession.param.appId = this.appId.trim();
    DemoSession.param.appName = this.appName.trim().length > 0 ? this.appName.trim() : '鸿蒙适配器测试';
    DemoSession.param.privacyAgreed = this.privacyAgreed;
  }

  private requestPermissions(): void {
    this.logText = '正在申请权限';
    const context = CsjHost.abilityContext;
    if (context === undefined) {
      this.logText = appendDemoLog(this.logText, 'Ability 上下文为空，无法申请权限');
      return;
    }
    this.permissionBusy = true;
    CsjSdk.requestPermissions(context).then((message: string) => {
      this.logText = appendDemoLog(this.logText, message);
      this.permissionBusy = false;
    }).catch((err: BusinessError) => {
      this.logText = appendDemoLog(this.logText, `申请权限失败 code=${err.code} ${err.message}`);
      this.permissionBusy = false;
    });
  }

  private startSdk(): void {
    this.logText = '正在初始化并启动 SDK';
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    if (context === undefined) {
      this.logText = appendDemoLog(this.logText, 'Ability 上下文为空。init 必须使用 UIAbility 的 context');
      return;
    }
    this.saveParam();
    this.initBusy = true;
    CsjSdk.initAndStart(context, DemoSession.param).then((report: CsjStartReport) => {
      this.initBusy = false;
      DemoSession.ready = report.code === 0 && report.ready;
      if (DemoSession.ready) {
        DemoSession.statusText = '初始化成功';
      } else if (report.code === 4200) {
        DemoSession.ready = true;
        DemoSession.statusText = '已初始化';
      } else {
        DemoSession.statusText = '初始化失败';
      }
      this.logText = appendDemoLog(this.logText, `code=${report.code} ${report.message}\nready=${report.ready}\nSDK ${report.sdkVersion}`);
    }).catch((err: BusinessError) => {
      this.initBusy = false;
      DemoSession.ready = false;
      DemoSession.statusText = '初始化失败';
      this.logText = appendDemoLog(this.logText, `初始化异常 code=${err.code} ${err.message}`);
    });
  }
}
