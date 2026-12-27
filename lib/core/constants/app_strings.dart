/// 集中管理所有用户可见文案，避免在代码中硬编码。
class AppStrings {
  // ── 通用 ──
  static const confirm = '确定';
  static const cancel = '取消';
  static const delete = '删除';
  static const copy = '复制';
  static const refresh = '刷新';
  static const retry = '重试';
  static const clear = '清除';
  static const loading = '处理中...';
  static const deleting = '删除中...';
  static const selectAll = '全选';
  static const deselectAll = '取消全选';
  static const batchDelete = '批量删除';
  static const move = '移动';
  static const moveToGroup = '移动到分组';
  static const moveToDefaultGroup = '移动至默认分组';
  static const rename = '重命名';
  static const sort = '排序';
  static const settings = '设置';
  static const about = '关于';
  static const more = '更多';
  static const edit = '编辑';
  static const read = '阅读';
  static const grid = '网格';
  static const list = '列表';
  static const random = '随机';
  static const group = '分组';
  static const allWorks = '全部';
  static const name = '名称';
  static const title = '标题';
  static const type = '类型';
  static const size = '大小';
  static const path = '路径';
  static const address = '地址';
  static const display = '显示';
  static const image = '图像';
  static const item = '项';
  static const countUnit = '部';
  static const loadFailed = '加载失败';
  static const noData = '暂无记录';
  static const justNow = '刚刚';
  static const selectMangaFirst = '请先选择漫画';
  static const selectManga = '请选择漫画';
  static const selectDirFirst = '请选择目录';
  static const irreversible = '此操作不可恢复';
  static const copyFailed = '复制失败';
  static const renameFailed = '重命名失败！';
  static const selectFolderFailed = '选择文件夹失败！';
  static const saveProgressFailed = '保存阅读进度失败';
  static const pageLoadError = '页面加载异常';
  static const tryBackOrRestart = '请尝试返回上一页或重启应用';
  static const deleteFailed = '删除失败';
  static const deleteSuccess = '删除成功';

  static String countUnitN(int count) => '$count 部';
  static String countMangaUnit(int count) => '$count 部漫画';
  static String pageCountP(int count) => '${count}P';
  static String selectedCountLabel(int selectedCount, String itemLabel) =>
      '已选 $selectedCount $itemLabel';
  static String selectedMangaCount(int count) => '已选 $count 部';
  static String selectedMangaCountUnit(int count) => '已选 $count 部漫画';

  // ── 书架 ──
  static const bookshelf = '书架';
  static const bookshelfEmpty = '书架为空';
  static const bookshelfEmptySubtitle = '添加本地漫画目录，或连接局域网书架';
  static const switchDirectory = '切换目录';
  static const lanBookshelf = '局域网书架';
  static const noFilteredWorks = '没有符合条件的漫画';
  static const emptyGroup = '这个分组还没有漫画';
  static const noMangaFound = '未发现漫画';
  static const noMangaFoundSubtitle = '当前目录下未发现漫画';
  static const local = '本机';
  static const lan = '局域网';
  static const searchHint = '搜索漫画...';
  static const noSearchResult = '无搜索结果';
  static const openRandomManga = '打开随机一本';
  static const continueReading = '继续阅读';

  static String confirmDeleteManga(String title) => '确定要删除《$title》吗？';
  static String confirmDeleteSelected(int count) =>
      '确定要删除已选的 $count 部漫画吗？';

  // ── 阅读设置 ──
  static const readingMode = '阅读模式';
  static const stripMode = '条漫模式';
  static const topToBottom = '从上到下';
  static const topToBottomDouble = '从上到下（双页）';
  static const leftToRight = '从左到右';
  static const leftToRightDouble = '从左到右（双页）';
  static const rightToLeft = '从右到左';
  static const rightToLeftDouble = '从右到左（双页）';
  static const volumeKeyPageTurn = '音量键翻页';
  static const volumeKeyPageTurnDesc = '使用音量键进行翻页操作';
  static const immersiveMode = '沉浸模式';
  static const immersiveModeDesc = '隐藏系统状态栏和导航栏';
  static const doublePageSpacing = '图片间距（双页）';
  static const stripSpacing = '图片间距（条漫模式）';
  static const contrast = '对比度';
  static const saturation = '饱和度';
  static const grayscaleMode = '黑白模式';
  static const grayscaleModeDesc = '将彩色图片转换为黑白显示';
  static const continueFromLastRead = '继续上次阅读';
  static const continueFromLastReadPosition = '继续上次阅读位置';
  static const startFromBeginning = '从头开始';
  static const chooseStartPosition = '选择是否从上次阅读位置开始';

  // ── 阅读器 ──
  static const deleteImage = '删除图片';
  static const deleteManga = '删除漫画';
  static const batchDeleteManga = '批量删除漫画';
  static const confirmDeleteImage = '确定要删除该图片吗？';
  static const confirmDeleteZipImage = '确定要从压缩包中删除该图片吗？';
  static const imageLoadFailedRetry = '图片加载失败，请返回重试';
  static const mangaInfo = '漫画信息';
  static const lastReadTime = '上次阅读时间';
  static const modifiedTime = '修改时间';
  static const pageCount = '页数';
  static const deleteImageFailed = '删除图片失败';
  static const deleteZipImageFailed = '删除ZIP图片失败';
  static const imageNotFound = '未找到该图片';
  static const copyMangaName = '复制漫画名';
  static const copyMangaNameFailed = '复制漫画名失败';
  static const mangaNameCopied = '已复制漫画名';

  static String pageIndicator(int lastReadPage, int pageCount) =>
      '第 ${lastReadPage + 1} 页 / 共 $pageCount 页';
  static String pageCountLabel(int count) => '$count 页';

  // ── 局域网 ──
  static const lanService = '局域网服务';
  static const lanServiceSubtitle = '启动服务器共享漫画给其他设备';
  static const startServer = '启动服务';
  static const stopServer = '停止服务';
  static const running = '● 运行中';
  static const notRunning = '○ 未启动';
  static const addressCopied = '地址已复制';
  static const tokenCopied = 'Token 已复制';
  static const wifiOnlyNotice = '此服务仅在当前 WiFi 网络下可访问';
  static const batteryNotice = '请关闭本应用的电池优化，否则锁屏或切到后台后服务可能被系统终止';
  static const dontShowAgain = '不再提示';
  static const serverRunningNotification = '漫画服务器运行中';
  static const serverRunningNotificationChannel = '漫画服务器运行状态通知';
  static const addServer = '添加服务器';
  static const deleteServer = '删除服务器';
  static const serverOffline = '服务器已离线';
  static const serverNoPaths = '该服务器没有配置漫画路径';
  static const manualConnect = '手动连接';
  static const connect = '连接';
  static const connectFailed = '连接失败';
  static const enterServerHost = '请输入服务器地址';
  static const scanQrCode = '扫描二维码';
  static const scanServerQrCode = '扫描服务器二维码';
  static const invalidQrCode = '无效的二维码，请扫描服务器页面的二维码';
  static const cameraOpenFailed = '无法打开相机，请尝试手动输入';
  static const connectFailedCheckServer = '连接失败，请检查服务器是否在线';
  static const invalidToken = '无效的访问令牌';

  static String serverSubtitle(String host, int port) => '$host:$port · 未连接';
  static String confirmDeleteServer(String name) => '确定要删除"$name"吗？';
  static String cannotConnectServer(String name) => '无法连接到 $name';
  static String connectedToServer(String name) => '已连接到 $name';

  // ── 阅读历史 ──
  static const readingHistory = '阅读历史';
  static const readingHistorySubtitle = '查看最近阅读的漫画';
  static const noHistory = '暂无阅读记录';
  static const noHistorySubtitle = '开始阅读你的第一本漫画吧';
  static const lastRead = '上次阅读';
  static const mangaMissing = '漫画文件不存在，可能已被移动或删除';
  static const loadHistoryFailed = '获取阅读历史失败';

  static String historySubtitle(String timeStr, int lastReadPage, int pageCount) =>
      '上次阅读: $timeStr  ·  进度: $lastReadPage/$pageCount 页';

  // ── 阅读统计 ──
  static const readingStats = '阅读统计';
  static const readingStatsSubtitle = '查看阅读数据统计';
  static const todayCount = '今日阅读';
  static const weekCount = '本周阅读';
  static const coverageRate = '阅读覆盖率';
  static const recentRead = '最近阅读: ';
  static const loadStatsFailed = '获取阅读统计失败';

  static String minutesAgo(int n) => '$n 分钟前';
  static String hoursAgo(int n) => '$n 小时前';
  static String daysAgo(int n) => '$n 天前';

  // ── 缓存管理 ──
  static const cacheManage = '缓存管理';
  static const cacheManageSubtitle = '管理应用缓存文件';
  static const imageCache = '图片缓存';
  static const imageCacheSubtitle = 'ZIP/EPUB 漫画解压缓存';
  static const logFiles = '日志文件';
  static const logFilesSubtitle = '应用运行日志';
  static const clearAllCache = '清除全部缓存';
  static const confirmClear = '确认清除';
  static const confirmClearAllContent = '将清除所有图片缓存和日志文件，确定继续？';
  static const imageCacheCleared = '图片缓存已清除';
  static const logsCleared = '日志已清除';
  static const clearFailed = '清除失败';
  static const logDirUnavailable = '日志目录不可用';
  static const noLogsToExport = '没有日志文件可导出';
  static const exportFailed = '导出失败';
  static const exportLogs = '导出日志';
  static const exportLogsSubtitle = '分享应用日志文件';

  // ── 更多 / 设置 ──
  static const manage = '管理';
  static const manageAllTags = '管理全部标签';
  static const finish = '完成';
  static const data = '数据';
  static const logs = '日志';
  static const appSettings = '应用设置';
  static const readingSettings = '阅读设置';
  static const readingSettingsSubtitle = '阅读器相关设置';
  static const theme = '主题';
  static const lightMode = '浅色模式';
  static const darkMode = '深色模式';
  static const followSystem = '跟随系统';
  static const switchTheme = '切换应用配色方案';
  static const bookshelfLayout = '书架布局';
  static const switchLayout = '切换漫画列表和网格展示';
  static const switchToList = '切换为列表';
  static const switchToGrid = '切换为网格';
  static const readingProgress = '阅读进度';
  static const resetToDefault = '重置为默认值';

  // ── 合并 / 归档 ──
  static const mangaActions = '漫画操作';
  static const mergeMangas = '合并漫画为合集';
  static const mergeMangasSubtitle = '将多部漫画按顺序合并为一个合集';
  static const mergeManga = '合并漫画';
  static const merge = '合并';
  static const mergeToCollection = '合并为合集';
  static const newCollection = '新建合集';
  static const enterCollectionName = '请输入合集名称';
  static const enterCollectionNameShort = '请输入合集名';
  static const fillCommonPrefix = '填入共有前缀';
  static const outputAsZip = '输出为 ZIP 压缩包';
  static const deleteSourceAfterMerge = '合并后删除原漫画';
  static const startMerge = '开始合并';
  static const selectMangasToMerge = '请选择要合并的漫画';
  static const targetExists = '目标路径已存在，请重新输入合集名';
  static const invalidCollectionName = r'合集名不能包含 \ / : * ? " < > | 等字符';
  static const reservedCollectionNameExt = '合集名不能以 .zip、.cbz、.epub 结尾';
  static const outputDirNotEmpty = '输出目录已存在且不为空';
  static const mergeOutputInsideSource = '输出位置不能位于待合并的漫画内部';
  static const merging = '正在合并...';
  static const mergeSuccess = '合并成功';
  static const mergeSourceDeleteFailed = '合并成功，部分原漫画未能删除';
  static const mergeFailed = '合并失败';
  static const mergeFailedEmptyOutput = '合并失败：输出目录为空';
  static const sourceDir = '源目录';
  static const outputDir = '输出目录';
  static const selectSourceDirHint = '选择包含漫画的目录';
  static const selectOutputDirHint = '选择合集保存的目录';
  static const selectSourceDirFirst = '请先选择源目录';
  static const noMangaInDir = '该目录下未发现漫画';

  static String confirmArchiveContent(int count) =>
      '将 $count 部漫画打包为 ZIP，校验成功后删除原图。已有同名 ZIP 或含其他文件、子目录的漫画会跳过。';

  static const archiveMangas = '归档漫画';
  static const archiveMangasSubtitle = '将漫画打包为 ZIP 压缩包';
  static const startArchive = '开始归档';
  static const confirmArchive = '确认归档';
  static const noMangaToArchive = '该目录下未发现可归档漫画';

  static String archiveDone(int count) => '归档完成：$count 部';
  static String archiveFail(String title) => '归档失败: $title';

  // ── 分组 ──
  static const groupManage = '分组管理';
  static const groupManageSubtitle = '管理书架分组';
  static const groupNameEmpty = '分组名不能为空';
  static const groupNameEmptyExclaim = '分组名不能为空！';
  static const groupNameTooLong = '分组名不能超过20个字符';
  static const createGroup = '新建分组';
  static const addGroup = '添加分组';
  static const addGroupFailed = '添加分组失败';
  static const enterGroupName = '请输入分组名称';
  static const groupNameExists = '该分组名已存在';
  static const renameGroup = '重命名分组';
  static const enterNewName = '请输入新名称';
  static const defaultGroup = '默认分组';
  static const defaultGroupReadonly = '默认分组不支持修改';
  static const deleteGroup = '删除分组';
  static const alsoDeleteMangasInGroup = '同时删除分组下漫画';
  static const groupMangasActionHint = '请选择对该分组下漫画的处理方式：';
  static const deleteGroupFailed = '删除分组失败';
  static const moveGroup = '移动分组';
  static const moveGroupFailed = '移动分组失败';
  static const resetGroup = '重置分组';
  static const resetGroupFailed = '重置分组失败';
  static const updateGroupState = '更新分组状态';
  static const updateGroupStateFailed = '更新分组状态失败';

  static String deleteGroupConfirm(String name) => '删除分组"$name"';

  // ── 路径管理 ──
  static const pathManage = '存储目录';
  static const pathManageSubtitle = '管理本地漫画存储目录';
  static const addPath = '添加存储目录';
  static const mangaSourcePath = '存储目录';
  static const noSourcePath = '尚未添加存储目录';
  static const noSourcePathList = '暂无存储目录';

  // ── 服务层 / 错误 ──
  static const loadMangasFailed = '加载漫画失败';
  static const loadRemoteMangasFailed = '加载远程漫画失败';
  static const refreshFailed = '刷新失败';
  static const refreshRemoteFailed = '刷新远程漫画失败';
  static const fetchMangasFailed = '获取漫画列表失败';
  static const fetchRemoteMangasFailed = '获取远程漫画列表失败';
  static const fetchRemoteGroupsFailed = '获取远程分组失败';
  static const loadGroupsFailed = '加载分组失败';
  static const deleteMangaFailed = '删除漫画失败';
  static const batchDeleteMangaFailed = '批量删除漫画失败';
  static const deleteDirFailed = '删除目录失败';
  static const deleteFileFailed = '删除文件失败';
  static const syncProgressFailed = '同步阅读进度到远程服务器失败';
  static const epubType = 'EPUB 电子书';
  static const zipType = 'ZIP 压缩包';
  static const folderType = '文件夹';

  static String deleteMangaFail(String title) => '删除漫画：$title失败';
  static String mangaDeleted(String title) => '已删除漫画：$title';
  static String remoteUnsupported(String operation) => '远程漫画不支持$operation';
  static String fetchPathsFailed(int status) => '获取路径列表失败: $status';
  static String fetchMangasFailedStatus(int status) => '获取漫画列表失败: $status';
  static String fetchMangaDetailFailed(int status) => '获取漫画详情失败: $status';
  static String fetchCoverFailed(int status) => '获取封面失败: $status';
  static String fetchPageListFailed(int status) => '获取页面列表失败: $status';
  static String fetchPageFailed(int status) => '获取页面失败: $status';
  static String updateProgressFailed(int status) => '更新阅读进度失败: $status';
  static String serviceInitError(String type) => '$type初始化错误';
  static String serviceReady(String type) => '$type准备就绪';
  static String serviceAfterReadyError(String type) => '$type afterReady错误';

  // ── 标签与作者 ──
  static const categoryBrowse = '分类浏览';
  static const authors = '作者';
  static const tags = '标签';
  static const noTagsYet = '暂未添加标签';
  static String tagOverflowCount(int count) => '+$count';
  static const category = '分类';
  static const filter = '筛选';
  static const browseByAuthor = '按作者浏览';
  static const browseByTag = '按标签浏览';
  static const unidentifiedAuthor = '未识别';
  static const untagged = '未打标签';
  static const allAuthors = '全部作者';
  static const authorRecognition = '作者识别';
  static const autoRecognizeNew = '自动识别新导入的漫画';
  static const recognitionRules = '识别规则';
  static const recognitionRulesHint = '按顺序匹配，首次匹配成功后停止';
  static const addRecognitionRule = '添加识别规则';
  static const recognitionTest = '识别测试';
  static const matchedRule = '命中规则';
  static const reRecognizeExisting = '重新识别已有漫画';
  static const reRecognizeAuthors = '重新识别作者';
  static const scanWorks = '扫描作品';
  static const fillableAuthors = '可补全作者';
  static const authorChanged = '作者发生变化';
  static const manuallyLocked = '手动锁定';
  static const unmatchedWorks = '未匹配';
  static const authorsToClear = '将清除已有作者';
  static const updateAutomaticResults = '更新已有的自动识别结果';
  static const confirmApply = '确认应用';
  static const ruleName = '规则名称';
  static const rulePattern = '正则表达式';
  static const restoreDefault = '恢复默认值';
  static const mangaInfoDisplay = '漫画信息显示';
  static const mangaTitleDisplay = '漫画名称';
  static const showParsedTitle = '仅显示书名';
  static const showOriginalName = '显示原始名称';
  static const showAuthor = '显示作者';
  static const showListTags = '列表模式显示标签';
  static const originalName = '原始名称';
  static const renameManga = '修改原始名称';
  static const renameFileHint = '将同时重命名本地文件，扩展名保持不变。';
  static const renameFolderHint = '将同时重命名本地漫画文件夹。';
  static const invalidMangaName = r'请填写有效名称，不能包含 \ / : * ? " < > | 或以句点结尾';
  static const mangaNameTaken = '该名称已被文件或书架记录占用，请换一个名称';
  static const renameBusy = '正在操作书架，请稍后重试';
  static const renameRecoveryFailed = '上次重命名未完成，请检查目录和存储权限后重启应用';
  static const renameLocalFailed = '重命名失败，请检查文件和存储权限';
  static const parsedTitle = '书名';
  static const recognitionSource = '识别来源';
  static const circle = '社团';
  static const restoreAutoRecognition = '恢复自动识别';
  static const saveChanges = '保存更改';
  static const searchOrCreateTag = '搜索或新建标签';
  static const searchAuthors = '搜索作者';
  static const filterWorks = '筛选作品';
  static const tagMatchAny = '任一';
  static const tagMatchAll = '全部';
  static const reset = '重置';
  static const createTag = '新建标签';
  static const editTag = '编辑标签';
  static const tagColor = '标签颜色';
  static const customColor = '自定义颜色';
  static const deleteTag = '删除标签';
  static const selectAuthor = '选择作者';
  static const enterAuthorName = '输入作者名';
  static const clearAuthor = '清空作者';
  static const ruleSavedNeedReRecognize = '规则已保存，可重新识别已有漫画';
  static const recognitionTimeout = '识别超时';
  static const recognitionFailed = '作者识别失败，请重试';
  static const recognitionIncomplete = '部分漫画未能完成识别，请重试';
  static const invalidRule = '规则无效';
  static const loadMetadataFailed = '加载漫画元数据失败';
  static const attachMetadataFailed = '加载漫画元数据失败';
  static const loadTagsFailed = '加载标签失败';
  static const loadUntaggedCountFailed = '加载未打标签数量失败';
  static const createTagFailed = '创建标签失败';
  static const updateTagFailed = '更新标签失败';
  static const deleteTagFailed = '删除标签失败';
  static const loadAuthorsFailed = '加载作者失败';
  static const loadUnidentifiedCountFailed = '加载未识别数量失败';
  static const saveAuthorFailed = '保存作者失败';
  static const restoreAutoRecognitionFailed = '恢复自动识别失败';
  static const saveTagsFailed = '保存标签失败';
  static const loadTagSelectionFailed = '加载标签选择状态失败';
  static const applyTagDiffFailed = '批量保存标签失败';
  static const saveRecognitionFailed = '保存识别结果失败';
  static const updateRecognitionVersionFailed = '更新识别版本失败';
  static const migrateMetadataFailed = '迁移元数据失败';
  static const inheritMergedTagsFailed = '合并标签失败';
  static const deleteMetadataFailed = '清理元数据失败';
  static const loadRulesFailed = '加载识别规则失败';
  static const createRuleFailed = '创建识别规则失败';
  static const updateRuleFailed = '更新识别规则失败';
  static const deleteRuleFailed = '删除识别规则失败';
  static const reorderRulesFailed = '调整规则顺序失败';
  static const restoreBuiltInRuleFailed = '恢复内置规则失败';
  static const loadCategoryWorksFailed = '加载分类作品失败';
  static const emptyTagName = '标签名不能为空';
  static const tagNameExists = '标签名已存在';
  static const builtInRuleReadonly = '内置规则不能删除';
  static const mangaMissingRecord = '漫画不存在';

  static String authorCountLabel(int count) => '$count 位';
  static String tagCountLabel(int count) => '$count 个';
  static String worksCount(int count) => '$count 部作品';
  static String viewWorksCount(int count) => '查看 $count 部作品';
  static String selectedWorksCount(int count) => '已选择 $count 部作品';
  static String deleteTagConfirm(int count) => '删除后将从 $count 部漫画中移除该标签';
  static String tagPartialCount(int selected, int total) => '$selected/$total';
  static String backfillSummary(int count) => '已补全 $count 部漫画的识别信息';
}
