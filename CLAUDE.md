# Manga Reader — Claude 项目规则

本仓库的架构、代码风格和实现约束写在 `.claude/rules/`。改代码前先遵守这些规则。

## 关键约束

1. **Page 不放业务逻辑** — 数据读写、状态变更在 Controller；UI 判断（如分流渲染）允许在 Page
2. **不要静态工具类做 UI** — 用 abstract class + 继承
3. **持久化用 storageService** — 通过 Setting 类封装，不用裸 `GetStorage()`
4. **不要碰 .g.dart** — 数据库变更用 build_runner
5. **所有 Controller 通过 Repository 访问数据**，不直接调 DAO 或 Service
6. **UiConfig 只放设计令牌** — 1-2 处使用的局部值直接内联，不要强行集中
7. **Obx 用于全局状态、GetBuilder 用于页面状态** — 页面内部用 `update(id)` 精确重绘，不要滥用 `Obx`
8. **状态极简的页面可以用 setState** — 不需要为每个页面建 Controller

## 规则文件

- `.claude/rules/architecture.md` — Page-Controller-State、Repository、GetX、服务生命周期
- `.claude/rules/widgets.md` — Widget 设计与目录划分
- `.claude/rules/code-style.md` — Dart 风格、路由、导入、UiConfig、数据库
- `.claude/rules/implementation.md` — 阅读进度、网格、EPUB、格式检测
