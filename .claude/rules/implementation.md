# 具体实现规范

## 阅读进度保存

- **缓存同步更新**：翻页时立即调用 `_updateCachesSync(index)` 更新 `localMangaService.settingPath2Mangas` 缓存
- **DB 防抖写入**：`_debouncedSaveProgress()` 使用 500ms `Timer` 防抖
- **退出时落盘**：`onClose()` 中取消定时器并立即 `_persistToDb()`
- **Controller 中保存**：保存逻辑在 `ReaderPageController`，不在 Page

## 网格布局

- 使用 `ListView.builder` + 手动 `Row` 分行（不用 `Wrap` 或 `GridView`）
- 卡片宽度通过 `LayoutBuilder.constraints.maxWidth` 精确计算，不用 `MediaQuery`
- 列数 `clamp(2, 5)` 防止单列
- 封面使用 `ExtendedImage` + `cacheWidth` 缓存解码尺寸

## EPUB 支持

- EPUB 本质是 ZIP，用 `archive` 包解压 + `xml` 包解析元数据
- 图片按 OPF spine 顺序加载，解析失败回退到自然排序
- 提取时 `entry.name.replaceAll('/', '_')` 处理子目录路径

## 格式检测

```dart
bool isZipFile(String path) =>
    path.endsWith('.zip') || path.endsWith('.cbz') || path.endsWith('.epub');
```

- 文件夹：type 1
- ZIP/CBZ：type 2
- EPUB：type 3
