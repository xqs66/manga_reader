# Widget 设计原则

## 共享布局用 abstract class，不用静态工具类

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

## 子类继承 > 回调参数

基类定义 abstract 方法让子类重写，比传回调参数（`itemBuilder`、`onTap`）更符合声明式 UI 范式。

## 避免嵌套地狱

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

## 页面级布局 vs 通用 Widget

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

## 目录按功能分组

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
