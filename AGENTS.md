# Manga Reader — 项目规范与架构文档

Codex 及其他读取 `AGENTS.md` 的智能体遵循本文。规则来源与仓库原 `CLAUDE.md` 一致。

## 运行

```bash
flutter pub get
dart run build_runner build
flutter run
```

## 架构分层

### Page-Controller-State 三层架构

```
lib/ui/pages/<feature>/
├── <feature>_page.dart          # 纯 UI，只负责 build 方法
├── <feature>_page_controller.dart  # 业务逻辑、状态变更
└── <feature>_page_state.dart    # 纯状态数据（无逻辑）
```

- **Page（View）**：只做声明式 UI 渲染，通过 `GetBuilder` 订阅 controller 的更新 ID。**不允许包含业务逻辑** — 所有条件判断、数据操作必须委托给 controller。
- **Controller**：持有 `state`，处理用户交互、调用 Repository、调用 `update([id])` 通知 UI。
- **State**：纯数据类。字段可以是 Rx 值，也可以被 Controller 直接修改后通过 `update(id)` 触发重绘。

新建功能时必须遵循此结构。**状态极简的页面**（如静态工具页、纯链接跳转页）可以不加 Controller，直接用 `StatefulWidget` + `setState` 管理少量局部状态。

### 泛型基类分层架构（跨页面复用）

当多个页面共享 **Controller 逻辑 + State 数据 + Page UI 布局** 时，抽象为三层泛型基类：

```
BaseState                           (抽象 state 基类)
  └── BaseController<S>              (抽象 controller 基类，泛型 S)
        └── BaseLayout<C, S> (mixin) (提供共享 UI 方法，on Widget)
```

- **State 基类**：共享的数据字段（如 `mangas`、`isSearchMode`）
- **Controller 基类**：共享的业务逻辑（如 `handleSearch`、`toggleLayout`），泛型 `S` 约束 state 类型
- **Layout mixin**：共享的 UI 方法（如 `buildSearchBox`、`buildBody`），通过 `C get controller` / `S get state` 注入；提供 `buildLayout(BuildContext)` 方法供子类 `build()` 调用

子类必须 override：
- `controller` / `state` — 通过 `Get.put` 注入具体 Controller
- `buildNormalAppBar(BuildContext)` — 定制页面 AppBar（非搜索模式）
- `buildNormalContent(BuildContext)` — 定制页面主内容（非搜索模式）
- `buildGridCard(BuildContext, int, Manga, double)` / `buildListTile(BuildContext, int, Manga)` — 定制卡片选择 UI

### Mixin vs Abstract Class 选择原则

- **优先用 mixin**：当不确定子类需要 `StatelessWidget` 还是 `StatefulWidget` 时（后者可能需要 RouteAware、AnimationController 等 mixin）。Mixin 声明 `on Widget`，子类自由选择父类
- **Layout 中传递 BuildContext**：共享抽象方法需要 `BuildContext` 时应作为参数传入（如 `buildNormalAppBar(BuildContext context)`），因为 mixin on Widget 无法访问 State 的 `context`

### 回调驱动 vs 控制器耦合

- **共享布局 Widget**（如 grid/list view）应接受 **回调函数**（`cardBuilder`、`tileBuilder`），不硬依赖具体 Controller 类型
- 页面通过闭包将 Controller 方法包装为回调，实现解耦

示例参见 `lib/ui/layout/manga_list_layout/manga_list_layout.dart`（Mixin）、`manga_list_layout_controller.dart`（基类 Controller）、`manga_list_layout_state.dart`（基类 State）。

### ServiceLifeCircleBean 生命周期

所有需要初始化/启动后处理的服务实现 `ServiceLifeCircleBean`：

```dart
class SomeService with ServiceBeanMixin implements ServiceLifeCircleBean {
  @override
  List<ServiceLifeCircleBean> get initDependencies => [storageService];

  @override
  Future<void> doInit() async { /* 初始化逻辑 */ }

  @override
  Future<void> doAfterReady() async { /* 启动后逻辑 */ }
}
```

- `initDependencies` 声明依赖，`main()` 中拓扑排序后串行初始化
- `doInit()` 在依赖就绪后、`runApp()` 前调用
- `doAfterReady()` 在 `GetMaterialApp.onReady` 中调用

### Repository 模式

所有数据操作通过 `MangaRepository` 接口，Controller 只依赖接口不依赖具体实现：

```dart
abstract class MangaRepository {
  Future<Result<List<Manga>>> loadMangasInDir(Directory dir);
  // ...
}
```

- 返回值统一使用 `Result<T>`（`Ok<T>` / `Err<T>`）
- Controller 中检查 `result is Err` 处理错误，不要 try-catch 包裹 Repository 调用
- `MangaRepositoryImpl` 中方法使用 `_guard()` 辅助消除 try-catch 模板

### 设置持久化

使用 `ReadSetting` / `PathSetting` / `ThemeSetting`，它们内部使用 `storageService` 读写：

```dart
class ReadSetting extends ConfigBean with ServiceBeanMixin {
  late final Rx<ReadingMode> readingMode;

  Future<void> saveReadingMode(ReadingMode value) async {
    readingMode.value = value;
    await saveConfig(key, value.index);
  }
}
```

**不要直接用 `GetStorage()` 或 `storageService.write()` 的魔法字符串**——始终通过 Setting 类的封装方法操作。

### GetX 状态管理

| 方式 | 适用场景 | 示例 |
|------|---------|------|
| `GetBuilder` + `update(id)` | **页面内局部状态**，通过 ID 精确控制重绘范围 | `update([bodyId])` 只重建 body 区域 |
| `Obx` / `.obs` | **全局跨页面状态**，如设置项被多个页面共用 | `readSetting.bookshelfLayout` 在书架页和设置页都读取 |

- `Obx` 用于全局的、跨页面的 Rx 值（如 `ReadSetting`、`ThemeSetting`）
- 页面内部的状态变化优先用 `GetBuilder` + `update(id)`，避免不必要的细粒度重绘
- `GetBuilder` 的 `id` 命名应语义化（`bodyId`、`appBarId`、`bottomBarId`），不随意取名

### 全局逻辑 vs 页面逻辑

- **全局业务逻辑**：跨页面复用的、与数据持久化相关的逻辑 → `Service` / `Repository` / `Setting` 层
- **页面 UI 逻辑**：仅在该页面内使用的交互逻辑 → Controller 层
- **纯 UI 呈现**：不涉及数据变更的视觉决策 → 允许在 Page 的 build 方法中直接判断

例如：判断“当前是列表还是网格布局”是 UI 呈现逻辑，允许在 Page 中读取 `readSetting.bookshelfLayout.value` 来分流渲染，**不要**把这层判断移到 Controller。

## Widget 设计原则

### 共享布局用 abstract class，不用静态工具类

当多个 Widget 共享布局逻辑时，创建 abstract class 作为基类，子类重写差异点：

```dart
abstract class GridLayout extends StatelessWidget {
  int get itemCount;
  Widget buildItem(BuildContext context, int index, double cardWidth);

  @override
  Widget build(BuildContext context) {
    // 布局算法在这里
  }
}

class MangaGridView extends GridLayout { ... }
class GroupGridView extends GridLayout { ... }
```

静态工具类 `XxxHelper.buildXxx(...)` 是过程式思维，应避免。

### 子类继承 > 回调参数

基类定义 abstract 方法让子类重写，比传回调参数（`itemBuilder`、`onTap`）更符合声明式 UI 范式。

### 避免嵌套地狱

Widget build 方法嵌套超过 3-4 层时，应提取为独立的 Widget 或私有方法。特别是 `showModalBottomSheet` / `showDialog` 的 builder 回调中，不要内联大段 UI。

```dart
// ❌ 页面中 60 行嵌套的 showModalBottomSheet builder
void _showSheet() {
  showModalBottomSheet(builder: (_) {
    return Padding(child: Column(children: [Container(child: ...)]));
  });
}

// ✓ 提取为独立 Widget
void _showSheet() {
  showModalBottomSheet(builder: (_) => const MySheet());
}
```

### 页面级布局 vs 通用 Widget

- **布局基类和通用布局组件**放在 `ui/layout/` 下，按功能分子目录：
  - `ui/layout/grid/` — 网格布局基类、通用网格视图、网格卡片组件
  - `ui/layout/list/` — 列表布局基类、通用列表视图、列表卡片组件
  - `ui/layout/manga_list_layout/` — 跨页面共享的 Mixin、Controller 基类、State 基类
- **页面专属布局/组件**（如 `GroupGridView`、`GroupHeader`）放在对应 page 目录下
- **通用 Widget**（如 `EmptyState`、`LoadingWidget`、dialogs、selection 组件）放在 `ui/widgets/` 下

```
ui/layout/grid/              # 网格布局基类 + 通用网格组件
ui/layout/list/              # 列表布局基类 + 通用列表组件
ui/layout/manga_list_layout/ # 跨页面共享的泛型基类
ui/pages/mangas/             # 书架页及其专属组件
ui/widgets/                  # 其他通用 widget
ui/widgets/dialogs/          # 弹窗组件
ui/widgets/selection/        # 选择模式 UI
```

### 目录按功能分组

```
lib/
├── ui/
│   ├── layout/       # 布局基类 + 通用布局组件
│   ├── pages/        # 页面
│   └── widgets/      # 通用 widget
├── core/
│   ├── mixin/        # 全局 mixin
│   ├── constants/
│   ├── enums/
│   ├── extensions/
│   ├── repository/
│   └── utils/
├── config/
├── database/
├── models/
├── routes/
├── service/
└── settings/
```

相关文件按功能分目录存放，不要全部扁平堆放。

## 代码风格

### Dart 语法

- **省略类名前缀**：`.circular(12)` 而非 `BorderRadius.circular(12)`
- **switch 表达式**：`return switch (state) { case1 => ..., case2 => ... }`
- **`late` 初始化**：构造函数体内赋值的字段用 `late`
- **`.obs` 扩展**：Rx 值统一声明为 `late final Rx<T> xxx;` 在 `applySavedConfigs()` 中赋值 `.obs`

### 路由注册

所有子页面必须在 `routes/routes.dart` 中注册为命名路由，页面间导航统一使用 `Get.toNamed(Routes.xxx)`，禁止 `Get.to(() => const XxxPage())`。

```dart
class Routes {
  static const String settings = '/settings';
  static final pages = [
    GetPage(name: settings, page: () => const SettingsPage()),
  ];
}
```

只有底部 Tab 页面和 BottomSheet 除外。

### 导入

- 使用 `package:manga_reader/...` 绝对路径
- 不要用相对路径的 `../../`，除非是同目录下的内部引用

### 注释

- **不写说明做什么的注释**（代码本身应该清晰）
- 只在 WHY 非显而易见时写注释（边界条件、workaround、隐藏约束）

### UI 配置

**放 `UiConfig` 的**：
- 被 3 处及以上引用的 UI 值
- 语义明确的“设计令牌”：主色、标准间距、卡片尺寸等
- 可能被全局调整的参数（如卡片高宽比、网格列宽）

**不放 `UiConfig` 的**（直接内联或 Widget 内 private const）：
- 只在 1-2 处使用的局部值（如某卡片内部的 padding）
- 与具体 Widget 实现强耦合、无复用可能的数值
- Flutter 标准常量（`Colors.black54`、`Colors.white` 等）

**判断标准**：如果加了之后要绞尽脑汁想变量名，或者命名无法精确传达“这是哪里的什么值”，就不要放入 `UiConfig`。宁可在 Widget 中用 `const EdgeInsets.fromLTRB(8, 12, 8, 6)` 内联，也比一个 `static const double cardTitleTopPadding = 12` 更好——后者脱离了上下文反而更难维护。

### 数据库

- **禁止手动修改 `.g.dart` 文件**，通过 `dart run build_runner build` 生成

## 具体实现规范

### 阅读进度保存

- **缓存同步更新**：翻页时立即调用 `_updateCachesSync(index)` 更新 `localMangaService.settingPath2Mangas` 缓存
- **DB 防抖写入**：`_debouncedSaveProgress()` 使用 500ms `Timer` 防抖
- **退出时落盘**：`onClose()` 中取消定时器并立即 `_persistToDb()`
- **Controller 中保存**：保存逻辑在 `ReaderPageController`，不在 Page

### 网格布局

- 使用 `ListView.builder` + 手动 `Row` 分行（不用 `Wrap` 或 `GridView`）
- 卡片宽度通过 `LayoutBuilder.constraints.maxWidth` 精确计算，不用 `MediaQuery`
- 列数 `clamp(2, 5)` 防止单列
- 封面使用 `ExtendedImage` + `cacheWidth` 缓存解码尺寸

### EPUB 支持

- EPUB 本质是 ZIP，用 `archive` 包解压 + `xml` 包解析元数据
- 图片按 OPF spine 顺序加载，解析失败回退到自然排序
- 提取时 `entry.name.replaceAll('/', '_')` 处理子目录路径

### 格式检测

```dart
bool isZipFile(String path) =>
    path.endsWith('.zip') || path.endsWith('.cbz') || path.endsWith('.epub');
```

- 文件夹：type 1
- ZIP/CBZ：type 2
- EPUB：type 3

## 关键约束

1. **Page 不放业务逻辑** — 数据读写、状态变更在 Controller；UI 判断（如分流渲染）允许在 Page
2. **不要静态工具类做 UI** — 用 abstract class + 继承
3. **持久化用 storageService** — 通过 Setting 类封装，不用裸 `GetStorage()`
4. **不要碰 .g.dart** — 数据库变更用 build_runner
5. **所有 Controller 通过 Repository 访问数据**，不直接调 DAO 或 Service
6. **UiConfig 只放设计令牌** — 1-2 处使用的局部值直接内联，不要强行集中
7. **Obx 用于全局状态、GetBuilder 用于页面状态** — 页面内部用 `update(id)` 精确重绘，不要滥用 `Obx`
8. **状态极简的页面可以用 setState** — 不需要为每个页面建 Controller
