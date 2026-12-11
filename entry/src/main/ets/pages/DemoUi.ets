import { router } from '@kit.ArkUI';

/** 回调方法单独占一行，内容统一缩进；不同日志之间空一行。 */
export function appendDemoLog(current: string, text: string): string {
  const separator: number = text.indexOf(': ');
  let entry: string = text;
  if (separator > 0) {
    const method: string = text.substring(0, separator);
    if (/^[A-Za-z][A-Za-z0-9]*$/.test(method)) {
      const content: string = text.substring(separator + 2)
        .split('\n')
        .map((line: string): string => `    ${line}`)
        .join('\n');
      entry = `${method}()\n${content}`;
    }
  }
  return current.length > 0 ? `${current}\n\n${entry}` : entry;
}

/**
 * 冷灰底、白卡片。边框上沿偏亮、下沿偏暗，再加投影，让块面有厚度。
 * 页面背景延伸进透明状态栏。
 */
export class DemoTheme {
  static readonly PAGE_BG: string = '#E7EDF6';
  static readonly CARD_BG: string = '#FFFFFF';
  static readonly INK: string = '#142033';
  static readonly MUTED: string = '#5C6B80';
  static readonly LINE: string = '#D5E0EF';
  static readonly ACCENT: string = '#2A4FE0';
  static readonly ACCENT_SOFT: string = '#E7EEFF';
  static readonly CHIP_WAIT_BG: string = '#FFF4D6';
  static readonly CHIP_WAIT_INK: string = '#8A4B00';
  static readonly CHIP_OK_BG: string = '#E5F8EC';
  static readonly CHIP_OK_INK: string = '#0E7A3A';
  static readonly CHIP_BAD_BG: string = '#FDECEC';
  static readonly CHIP_BAD_INK: string = '#B42318';
  static readonly TEXT_PRIMARY: string = '#142033';
  static readonly TEXT_SECONDARY: string = '#5C6B80';

  static raisedBorder(): BorderOptions {
    return {
      width: { top: 1, right: 1, bottom: 2, left: 1 },
      color: { top: '#FFFFFF', right: '#D5E0EF', bottom: '#B7C6DB', left: '#D5E0EF' }
    };
  }

  static raisedShadow(): ShadowOptions {
    return { radius: 18, color: '#33244668', offsetX: 0, offsetY: 8 };
  }
}

/** 当前页面的强调色，由首页入口在跳转前写入。 */
export class DemoTone {
  static mark: string = '#2A4FE0';
  static light: string = '#6A94FF';
  static deep: string = '#1636B0';
  static glow: string = '#662A4FE0';

  static use(mark: string, light: string, deep: string, glow: string): void {
    DemoTone.mark = mark;
    DemoTone.light = light;
    DemoTone.deep = deep;
    DemoTone.glow = glow;
  }
}

@Builder
export function demoHeader(title: string) {
  Column() {
    Row() {
      Row() {
        Text('返回')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(DemoTone.mark)
      }
      .height(34)
      .padding({ left: 14, right: 14 })
      .backgroundColor('#FFFFFF')
      .borderRadius(17)
      .border(DemoTheme.raisedBorder())
      .shadow({ radius: 8, color: DemoTone.glow, offsetX: 0, offsetY: 3 })
      .onClick(() => {
        router.back();
      })
      Text(title)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(DemoTheme.INK)
        .margin({ left: 12 })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
  }
  .width('100%')
  .backgroundColor(DemoTheme.PAGE_BG)
  .shadow({ radius: 14, color: '#14244668', offsetX: 0, offsetY: 5 })
  .zIndex(1)
  .clip(false)
}

@Component
export struct DemoField {
  @Prop label: string = '';
  @Link value: string;
  @Prop placeholder: string = '';

  build() {
    Column() {
      Text(this.label)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(DemoTheme.MUTED)
        .width('100%')
      TextInput({ text: this.value, placeholder: this.placeholder })
        .height(48)
        .margin({ top: 8 })
        .padding({ left: 14, right: 14 })
        .fontSize(16)
        .fontColor(DemoTheme.INK)
        .placeholderColor('#8B9BB0')
        .caretColor(DemoTone.mark)
        .backgroundColor('#FFFFFF')
        .borderRadius(14)
        .border(DemoTheme.raisedBorder())
        .shadow({ radius: 10, color: '#24244668', offsetX: 0, offsetY: 4 })
        .onChange((input: string) => {
          this.value = input;
        })
    }
    .width('100%')
    .margin({ bottom: 16 })
    .alignItems(HorizontalAlign.Start)
  }
}

@ComponentV2
export struct DemoButton {
  @Param text: string = '';
  @Param allowTap: boolean = true;
  @Event onTap: () => void = (): void => {
  };

  build() {
    Row() {
      Text(this.text)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.allowTap ? '#FFFFFF' : '#5C6B80')
    }
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
    .borderRadius(16)
    .margin({ bottom: 14 })
    .linearGradient(this.buttonFill())
    .border(this.buttonEdge())
    .shadow(this.buttonShadow())
    .onClick(() => {
      if (this.allowTap) {
        this.onTap();
      }
    })
  }

  private buttonFill(): LinearGradientOptions {
    if (this.allowTap) {
      return {
        angle: 165,
        colors: [[DemoTone.light, 0], [DemoTone.deep, 1]]
      };
    }
    return {
      angle: 180,
      colors: [['#F4F7FB', 0], ['#E2E8F1', 1]]
    };
  }

  private buttonEdge(): BorderOptions {
    if (this.allowTap) {
      return {
        width: { top: 1, right: 1, bottom: 2, left: 1 },
        color: { top: DemoTone.light, right: DemoTone.mark, bottom: DemoTone.deep, left: DemoTone.mark }
      };
    }
    return DemoTheme.raisedBorder();
  }

  private buttonShadow(): ShadowOptions {
    if (this.allowTap) {
      return { radius: 14, color: DemoTone.glow, offsetX: 0, offsetY: 6 };
    }
    return { radius: 6, color: '#14244668', offsetX: 0, offsetY: 2 };
  }
}

class DemoLogItem {
  id: string = '';
  method: string = '';
  content: string = '';
  callback: boolean = false;
}

@Component
export struct DemoLog {
  @Prop text: string = '';

  build() {
    Column() {
      Row() {
        Text('回调日志')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(DemoTheme.INK)
        Text(`${this.parseItems().length} 条`)
          .layoutWeight(1)
          .textAlign(TextAlign.End)
          .fontSize(12)
          .fontColor(DemoTheme.MUTED)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row()
        .width('100%')
        .height(1)
        .backgroundColor('#E6ECF4')
        .margin({ top: 12, bottom: 12 })

      if (this.text.trim().length === 0) {
        Text('暂无日志')
          .width('100%')
          .fontSize(13)
          .fontColor(DemoTheme.MUTED)
      } else {
        ForEach(this.parseItems(), (item: DemoLogItem, index: number) => {
          this.logItem(item, index)
        }, (item: DemoLogItem): string => item.id)
      }
    }
    .width('100%')
    .padding(14)
    .alignItems(HorizontalAlign.Start)
    .backgroundColor('#FFFFFF')
    .borderRadius(18)
    .border(DemoTheme.raisedBorder())
    .shadow(DemoTheme.raisedShadow())
  }

  @Builder
  logItem(item: DemoLogItem, index: number) {
    Column() {
      Row() {
        Text(item.method)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(item.callback ? DemoTone.deep : DemoTheme.MUTED)
        Text(`#${this.sequence(index)}`)
          .layoutWeight(1)
          .textAlign(TextAlign.End)
          .fontSize(11)
          .fontColor(DemoTheme.MUTED)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .backgroundColor(item.callback ? '#E7F0FF' : '#EDF2F7')
      .borderRadius({ topLeft: 12, topRight: 12 })

      Text(item.content)
        .width('100%')
        .fontSize(13)
        .fontColor(DemoTheme.INK)
        .lineHeight(21)
        .padding(12)
        .backgroundColor(item.callback ? '#F5F8FD' : '#F7F9FB')
        .borderRadius({ bottomLeft: 12, bottomRight: 12 })
    }
    .width('100%')
    .margin({ bottom: 12 })
    .alignItems(HorizontalAlign.Start)
    .borderRadius(12)
    .border({ width: 1, color: item.callback ? '#D9E5F5' : '#E2E9F0' })
    .clip(true)
  }

  private parseItems(): DemoLogItem[] {
    if (this.text.trim().length === 0) {
      return [];
    }
    return this.text.split('\n\n').map((block: string, index: number): DemoLogItem => {
      const lines: string[] = block.split('\n');
      const callback: boolean = /^[A-Za-z][A-Za-z0-9]*\(\)$/.test(lines[0]);
      const item = new DemoLogItem();
      item.id = `${index}_${lines[0]}`;
      item.callback = callback;
      item.method = callback ? lines[0] : '信息';
      item.content = callback ? lines.slice(1).map((line: string): string => {
        return line.startsWith('    ') ? line.substring(4) : line;
      }).join('\n') : block;
      return item;
    });
  }

  private sequence(index: number): string {
    return index < 9 ? `0${index + 1}` : `${index + 1}`;
  }
}
