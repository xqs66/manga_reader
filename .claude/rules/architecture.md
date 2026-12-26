# 架构分层

## Page-Controller-State 三层架构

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

## 泛型基类分层架构（跨页面复用）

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

## Mixin vs Abstract Class 选择原则

- **优先用 mixin**：当不确定子类需要 `StatelessWidget` 还是 `StatefulWidget` 时（后者可能需要 RouteAware、AnimationController 等 mixin）。Mixin 声明 `on Widget`，子类自由选择父类
- **Layout 中传递 BuildContext**：共享抽象方法需要 `BuildContext` 时应作为参数传入（如 `buildNormalAppBar(BuildContext context)`），因为 mixin on Widget 无法访问 State 的 `context`

## 回调驱动 vs 控制器耦合

- **共享布局 Widget**（如 grid/list view）应接受 **回调函数**（`cardBuilder`、`tileBuilder`），不硬依赖具体 Controller 类型
- 页面通过闭包将 Controller 方法包装为回调，实现解耦

示例参见 `lib/ui/layout/manga_list_layout/manga_list_layout.dart`（Mixin）、`manga_list_layout_controller.dart`（基类 Controller）、`manga_list_layout_state.dart`（基类 State）。

## ServiceLifeCircleBean 生命周期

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

## Repository 模式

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

## 设置持久化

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

## GetX 状态管理

| 方式 | 适用场景 | 示例 |
|------|---------|------|
| `GetBuilder` + `update(id)` | **页面内局部状态**，通过 ID 精确控制重绘范围 | `update([bodyId])` 只重建 body 区域 |
| `Obx` / `.obs` | **全局跨页面状态**，如设置项被多个页面共用 | `readSetting.bookshelfLayout` 在书架页和设置页都读取 |

- `Obx` 用于全局的、跨页面的 Rx 值（如 `ReadSetting`、`ThemeSetting`）
- 页面内部的状态变化优先用 `GetBuilder` + `update(id)`，避免不必要的细粒度重绘
- `GetBuilder` 的 `id` 命名应语义化（`bodyId`、`appBarId`、`bottomBarId`），不随意取名

## 全局逻辑 vs 页面逻辑

- **全局业务逻辑**：跨页面复用的、与数据持久化相关的逻辑 → `Service` / `Repository` / `Setting` 层
- **页面 UI 逻辑**：仅在该页面内使用的交互逻辑 → Controller 层
- **纯 UI 呈现**：不涉及数据变更的视觉决策 → 允许在 Page 的 build 方法中直接判断

例如：判断“当前是列表还是网格布局”是 UI 呈现逻辑，允许在 Page 中读取 `readSetting.bookshelfLayout.value` 来分流渲染，**不要**把这层判断移到 Controller。
