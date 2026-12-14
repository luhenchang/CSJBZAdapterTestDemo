# CSJBZAdapterTestDemo

GroMore（穿山甲聚合）自定义 Adapter `@beizi/adapter_biz` 的**独立测试工程**。

与源码工程 `CustomAdapterApp` 的区别：本工程不携带 Adapter 源码模块，而是直接集成已打好的
`entry/libs/adapter_biz.har`，用来验证「Adapter 以 HAR 交付后，业务方接入是否可用」。

## 环境要求

| 项 | 值 |
| --- | --- |
| DevEco Studio | 5.0.x 及以上（modelVersion 6.0.1） |
| SDK | `compatibleSdkVersion` / `targetSdkVersion` = `5.0.1(13)` |
| ohpm 仓库 | 见 `.ohpmrc`：`ohpm.openharmony.cn` + `artifact.bytedance.com/repository/byted-ohpm` |

## 目录结构

```text
CSJBZAdapterTestDemo/
├── AppScope/                     # bundleName、版本、应用图标https://github.com/luhenchang/CSJBZAdapterTestDemo.git
├── entry/
│   ├── libs/adapter_biz.har      # 被测 Adapter（由 CustomAdapterApp 打包产出）
│   ├── oh-package.json5          # @beizi/adapter_biz -> file:./libs/adapter_biz.har
│   ├── build-profile.json5       # runtimeOnly.packages 声明动态加载的包
│   └── src/main/
│       ├── ets/csj/              # GroMore 封装：初始化、开屏、插屏、原生、激励
│       ├── ets/pages/            # 测试页面
│       └── resources/rawfile/    # 各广告类型的测试代码位配置
├── build-profile.json5           # 只含 entry 模块；signingConfigs 为空
└── oh-package.json5              # @csj/openadsdk 7.7.0、@csj/adapter_ks 3.0.6-7
```

## 使用步骤

1. 用 DevEco Studio 打开本工程，执行 `ohpm install --all`（或让 IDE 自动同步）。
2. 配置签名：`File > Project Structure > Project > Signing Configs` 勾选
   `Automatically generate signature`。仓库里刻意不包含 `signingConfigs`，其中的证书路径与
   口令是本机私有的，不应提交。
3. 连接真机，运行 `entry` 模块。
4. 首页按顺序进入各测试页：

   | 序号 | 页面 | 说明 |
   | --- | --- | --- |
   | 01 | 初始化 | AppId、隐私授权、SDK 启动 |
   | 02 | 开屏 | 渲染成功后自动展示 |
   | 03 | 插屏 | 先加载，再单独展示 |
   | 04 | 原生模板 | 模板素材渲染到页面 |
   | 05 | 自渲染 | 图片、标题、按钮自行排布 |
   | 06 | 激励视频 | 加载成功后自动播放 |

   默认 AppId 为 `5941248`，可在「初始化」页改。

## 更新 Adapter

Adapter 有改动时，在 `CustomAdapterApp` 里重新打包 HAR，然后覆盖本工程的文件即可：

```text
CustomAdapterApp/adapter_biz/build/default/outputs/default/adapter_biz.har
    ->  CSJBZAdapterTestDemo/entry/libs/adapter_biz.har
```

覆盖后重新 `ohpm install --all` 再构建，无需改依赖声明。

## 注意事项

- **包名**：`AppScope/app.json5` 中的 `bundleName` 保持为 `com.example.customadapterapp`，
  它与 GroMore 后台的应用配置绑定。换包名前请先在后台同步添加，否则会出现无广告填充。
- **runtimeOnly**：GroMore 按模块名动态加载自定义 Adapter，因此
  `entry/build-profile.json5` 的 `runtimeOnly.packages` 必须包含 `@csj/openadsdk` 与
  `@beizi/adapter_biz`。漏掉不会编译报错，但运行时加载 Adapter 失败。
- **后台配置**：代码位要用 GroMore 后台的 Custom ADN 配置，BZ 的 `spaceId` 配在后台，
  业务侧只传 GroMore 代码位 ID。
- `oh-package-lock.json5` 不入库（见 `.gitignore`），其中的解析路径与本机 `oh_modules` 相关。

## 集成文档

Adapter 的完整接入说明（配置、初始化、各广告形态、常见问题、上线前检查）见：
https://luhenchang.github.io/CSJBZAdapter-/
