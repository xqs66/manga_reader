# 代码风格

## Dart 语法

- **省略类名前缀**：`.circular(12)` 而非 `BorderRadius.circular(12)`
- **switch 表达式**：`return switch (state) { case1 => ..., case2 => ... }`
- **`late` 初始化**：构造函数体内赋值的字段用 `late`
- **`.obs` 扩展**：Rx 值统一声明为 `late final Rx<T> xxx;` 在 `applySavedConfigs()` 中赋值 `.obs`

## 路由注册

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

## 导入

- 使用 `package:manga_reader/...` 绝对路径
- 不要用相对路径的 `../../`，除非是同目录下的内部引用

## 注释

- **不写说明做什么的注释**（代码本身应该清晰）
- 只在 WHY 非显而易见时写注释（边界条件、workaround、隐藏约束）

## UI 配置

**放 `UiConfig` 的**：
- 被 3 处及以上引用的 UI 值
- 语义明确的“设计令牌”：主色、标准间距、卡片尺寸等
- 可能被全局调整的参数（如卡片高宽比、网格列宽）

**不放 `UiConfig` 的**（直接内联或 Widget 内 private const）：
- 只在 1-2 处使用的局部值（如某卡片内部的 padding）
- 与具体 Widget 实现强耦合、无复用可能的数值
- Flutter 标准常量（`Colors.black54`、`Colors.white` 等）

**判断标准**：如果加了之后要绞尽脑汁想变量名，或者命名无法精确传达“这是哪里的什么值”，就不要放入 `UiConfig`。宁可在 Widget 中用 `const EdgeInsets.fromLTRB(8, 12, 8, 6)` 内联，也比一个 `static const double cardTitleTopPadding = 12` 更好——后者脱离了上下文反而更难维护。

## 数据库

- **禁止手动修改 `.g.dart` 文件**，通过 `dart run build_runner build` 生成
