# DayMoment

> 把日子，翻成温柔的一页。

一个**纯本地存储**的纪念日 / 天数记录 Android 应用。正向计时（在一起第 N 天）与倒计时（距离 N 天）皆可，支持公历 / 农历、自定义提醒、置顶、导出存图与桌面小组件。基于 Flutter 3.24.5 构建，无任何联网与账号体系。

---

## 功能特性

- **双计时模式**：正向累计（正数）与倒计时，年度 / 月度重复自动滚动到下一次
- **公历 / 农历**：全中文日期选择，支持农历闰月、年份快速选择
- **置顶**：图钉标记重要日子，置顶项优先展示（卡片视图与列表视图均支持）
- **自定义提醒**：按天数 / 指定日期提醒，支持天 / 月 / 年单位，并可设置「提前 N 天每天提醒」
- **双视图**：大图卡片 / 简洁列表自由切换
- **导出存图**：DaysMatter 风格导出卡片（木纹底 + 橙色缝线 + 网格纸数字区），可分享或存图到相册
- **个性化设置**：字体大小（4 档）、背景配色（原木纹 + 6 种纯色）、深色模式
- **桌面小组件**：2×1 / 4×2 两种尺寸（Kotlin 原生实现）
- **本地通知**：精确到时分，支持提前多天逐日调度

所有数据仅保存在本机，不上传、不同步。

---

## 环境要求

- **Flutter** 3.24.5 / **Dart** 3.5.4
- **JDK** 17（本项目通过 `flutter config --jdk-dir` 指定）
- **Android SDK** 35 + Build-Tools；`minSdk 24` / `targetSdk 35`
- 国内网络可配置镜像：
  ```bash
  export PUB_HOSTED_URL=https://pub.flutter-io.cn
  export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
  ```

> 项目 `android/local.properties` 含本机 SDK / Flutter 路径，**已加入 `.gitignore`，需本地生成**。

---

## 快速开始

```bash
# 1. 获取依赖
flutter pub get

# 2. 生成 Isar 代码（修改数据模型后需要重新执行）
dart run build_runner build --delete-conflicting-outputs

# 3. 连接设备 / 模拟器后运行
flutter run
```

---

## 打包

```bash
# Debug 包
flutter build apk --debug
# 产物：build/app/outputs/flutter-apk/app-debug.apk

# Release 包
flutter build apk --release
# 产物：build/app/outputs/flutter-apk/app-release.apk
```

### 签名与升级

- 本项目使用**自有正式签名**（`android/key.properties` + `android/app/daymoment-release.jks`，两者已加入 `.gitignore`，不会上传）。签名主体为 `CN=laosuye`。
- 换用正式签名后，与旧 debug 版签名不同，Android 会拒绝覆盖安装——需先卸载旧版。**这同时会清空旧的 debug 测试数据**，正好从干净状态开始。
- 后续每次升级只要继续用同一把密钥，即可直接覆盖安装，应用数据（Isar 数据库、SharedPreferences 设置）**完整保留**。
- 请妥善保管 `daymoment-release.jks` 与密钥密码：**密钥丢失将无法为应用签名升级，泄露则他人可冒充你发布应用**。
- 每次升级需递增 `pubspec.yaml` 的版本号（`1.0.0+1` 中的 `+1` 为 `versionCode`）。

### 分包构建

默认 `flutter build apk --release` 会打出包含 3 种 CPU 架构的通用包（约 90MB）。推荐按架构分包以减小体积：

```bash
flutter build apk --release --split-per-abi
# 产物：
#   app-armeabi-v7a-release.apk  (~51MB)
#   app-arm64-v8a-release.apk    (~54MB，现代真机推荐)
#   app-x86_64-release.apk       (~55MB，模拟器用)
```

真机安装时选 `arm64-v8a` 包即可。体积大头来自 Flutter 引擎原生库与 3 个中文字体（约 51MB），属正常现象。

---

## 目录结构

```
lib/
  core/             # 常量、主题（AppColors/AppShadows）、路由、日期/农历工具
  data/
    models/         # Isar 数据模型（DayEvent / Milestone）
    repositories/   # 数据仓库
    settings/       # SettingsStore（SharedPreferences 封装）
  providers/        # Riverpod Provider（手写，无 codegen）
  features/
    home/           # 首页（双视图卡片）
    add/            # 新增 / 编辑
    detail/         # 详情页 + 导出存图
    settings/       # 设置页
  services/         # 通知 / 分享 / Widget 桥接
  shared/widgets/   # 通用组件（木纹背景、导出卡片、提醒弹窗、启动页等）
android/app/src/main/
  kotlin/...        # MainActivity + 2×1 / 4×2 AppWidgetProvider
  res/              # Widget 布局、drawable、启动背景、values
plugins/gal/        # gal 插件本地 fork（见下方说明）
assets/
  fonts/            # Noto Sans SC + Arial Black 字体
  images/           # 启动图、木纹背景图
```

---

## 关键适配说明

1. **gal 本地 fork（`plugins/gal/`）**：pub.dev 的 `gal 2.3.3` 使用 `flutter.compileSdkVersion`，与 Flutter 3.24 插件加载机制不兼容；`gal 3.x` 要求 Dart 3.11。故将 2.3.3 复制到本地，把 `android/build.gradle` 中的 `compileSdk flutter.compileSdkVersion` 改为固定 `compileSdk 35`，`pubspec.yaml` 以 `path` 依赖引用。
2. **Isar 生成代码**：`lib/data/models/day_event.g.dart` 由 build_runner 生成，已提交。修改模型字段后需重新运行 build_runner。
3. **AGP 8 兼容**：`android/build.gradle` 的 `subprojects.afterEvaluate` 为老插件（如 `isar_flutter_libs`）自动补 `namespace`，避免 "Namespace not specified" 错误。
4. **依赖版本差异**：实际解析到 `share_plus 10.1.4`（`Share.shareXFiles`）、`lunar 1.7.9`（闰月用负月份），代码已按真实 API 适配。
5. **排序**：数据层只负责取数，排序统一在内存 `sortEvents()` 完成，避免依赖 Isar 生成方法名（版本间不稳定）。
6. **Android 12+ 启动图**：系统 SplashScreen 图标设为透明、背景色与品牌启动图一致，使系统 splash「隐形」，视觉上点开 App 直接进入品牌启动页；Flutter 侧另有 `SplashScreen` 组件兜底。

---

## 技术栈

| 层面 | 技术 |
| --- | --- |
| 框架 | Flutter 3.24.5 / Dart 3.5.4 |
| 状态管理 | Riverpod |
| 路由 | go_router |
| 本地数据库 | Isar |
| 设置持久化 | shared_preferences |
| 通知 | flutter_local_notifications + timezone |
| 农历 | lunar |
| 分享 / 存图 | share_plus + gal（本地 fork） |
| 本地化 | flutter_localizations（zh_CN） |
| 桌面小组件 | Kotlin AppWidgetProvider |

---

## 已知限制

- 桌面小组件天数在跨零点后由 `ACTION_DATE_CHANGED` 广播触发重算。
- 分享长图通过 `RepaintBoundary` 以 `pixelRatio 3.0` 截取导出卡片，非固定分辨率离屏画布。
- 数据备份 / 导出导入尚未实现（计划中）。
- release 包使用自有正式签名；请妥善保管密钥文件与密码，升级时保持签名一致。
