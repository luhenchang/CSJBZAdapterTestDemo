import { CsjInitParam } from '../csj/CsjInitParam';

/** 各页面共用的配置和 SDK 状态。从子页返回首页时能看到最新结果。 */
export class DemoSession {
  static param: CsjInitParam = new CsjInitParam();
  static statusText: string = '未初始化';
  static ready: boolean = false;
}
