import { AdSlot, AdSlotBuilder, CSJAdSdk } from '@csj/openadsdk';

export type AdLog = (text: string, done: boolean) => void;

export function prepareAdRequest(codeId: string, name: string, onLog: AdLog): boolean {
  if (!CSJAdSdk.isSdkReady()) {
    onLog('SDK 尚未启动，请先初始化并启动', true);
    return false;
  }
  if (codeId.length === 0) {
    onLog(`${name}广告位不能为空`, true);
    return false;
  }
  return true;
}

interface BeiziRequestExtra {
  materialInfo?: number;
  sensorInfo?: number;
  auctionInfo?: number;
  rwUserId?: string;
  rwCustomData?: string;
}

interface CsjMediaExtra {
  beizi?: BeiziRequestExtra;
}

/** 各渠道使用独立命名空间，贝智 Adapter 只读取 mediaExtra.beizi。 */
export function buildBeiziMediaExtra(): string {
  const extra: CsjMediaExtra = {
    beizi: {
      materialInfo: 101,
      sensorInfo: 1,
      auctionInfo: 1,
      rwUserId: 'user_001',
      rwCustomData: JSON.stringify({ scene: 'level_10', orderId: 'order_001' })
    }
  };
  return JSON.stringify(extra);
}

export function buildAdSlot(codeId: string, width: number, height: number = 0): AdSlot {
  const builder = new AdSlotBuilder().setCodeId(codeId).setAdCount(2);
  builder.setMediaExtra(buildBeiziMediaExtra());
  if (width > 0) {
    builder.setAcceptSize(width, height);
  }
  return builder.build();
}
