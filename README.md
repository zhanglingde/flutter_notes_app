# Flutter 笔记应用

一个功能完整的 Flutter 笔记应用，类似于闪念笔记 SnapNote，支持富文本编辑、标签管理、本地存储等功能。

## 功能特性

### ✅ 已实现功能

1. **富文本编辑器**
   - 粗体、斜体、下划线、删除线
   - 文字颜色和背景色
   - 标题样式（H1-H6）
   - 有序列表和无序列表
   - 引用块
   - 链接插入
   - 撤销/重做
   - 清除格式

2. **笔记管理**
   - 创建、编辑、删除笔记
   - 笔记置顶功能
   - 实时自动保存
   - 标题编辑
   - 创建和更新时间显示

3. **标签系统**
   - 添加/删除标签
   - 按标签筛选笔记
   - 标签列表显示

4. **搜索功能**
   - 全文搜索（标题 + 内容）
   - 实时搜索结果

5. **本地存储**
   - SQLite 数据库持久化
   - 支持离线使用

6. **三栏布局**
   - 左侧：导航栏 + 统计信息 + 标签列表
   - 中间：笔记列表 + 搜索
   - 右侧：富文本编辑器

## 技术栈

- **Flutter**: 跨平台 UI 框架
- **flutter_quill**: 富文本编辑器
- **sqflite**: SQLite 数据库
- **provider**: 状态管理
- **path_provider**: 文件路径管理
- **intl**: 日期格式化
- **uuid**: 唯一 ID 生成

## 项目结构

```
lib/
├── main.dart                 # 应用入口
├── models/
│   └── note.dart            # 笔记数据模型
├── services/
│   └── database_service.dart # 数据库服务
├── providers/
│   └── notes_provider.dart  # 状态管理
├── widgets/
│   ├── sidebar.dart         # 左侧导航栏
│   ├── notes_list.dart      # 笔记列表
│   ├── note_detail.dart     # 笔记详情
│   └── rich_text_editor.dart # 富文本编辑器
└── pages/
    └── home_page.dart       # 主页面
```

## 安装和运行

### 1. 环境要求

- Flutter SDK >= 3.0.0
- Dart SDK >= 3.0.0

### 2. 安装依赖

```bash
cd flutter_notes_app
flutter pub get
```

### 3. 运行应用

```bash
# 桌面应用 (Windows/macOS/Linux)
flutter run -d windows
flutter run -d macos
flutter run -d linux

# 移动应用
flutter run -d android
flutter run -d ios

# Web 应用
flutter run -d chrome
```

## 使用说明

### 创建笔记
1. 点击左上角的 **+** 按钮
2. 或者在空白状态点击"创建第一篇笔记"

### 编辑笔记
1. 在中间列表选择要编辑的笔记
2. 点击标题可以编辑标题
3. 使用工具栏进行富文本编辑

### 添加标签
1. 在笔记详情页点击"添加标签"按钮
2. 输入标签名称并确认
3. 点击标签的 X 图标可以删除标签

### 搜索笔记
在笔记列表顶部的搜索框输入关键词，支持搜索标题和内容

### 筛选笔记
点击左侧标签列表中的标签，可以筛选包含该标签的笔记

### 置顶笔记
1. 在笔记列表点击笔记卡片的 ⋯ 菜单
2. 或在笔记详情页点击图钉图标

### 删除笔记
1. 在笔记列表点击笔记卡片的 ⋯ 菜单选择"删除"
2. 或在笔记详情页点击删除图标

## 核心代码说明

### 富文本编辑器集成

```dart
// 使用 flutter_quill 实现富文本编辑
QuillEditor.basic(
  configurations: QuillEditorConfigurations(
    controller: _controller,
    readOnly: false,
    placeholder: '开始输入...',
  ),
)

// 工具栏配置
QuillToolbar.simple(
  configurations: QuillToolbarConfigurations(
    controller: _controller,
    showBoldButton: true,
    showItalicButton: true,
    // ... 更多配置
  ),
)
```

### 数据持久化

```dart
// 保存笔记内容为 JSON
final json = jsonEncode(_controller.document.toDelta().toJson());

// 加载笔记内容
final doc = Document.fromJson(jsonDecode(json));
_controller = QuillController(document: doc, selection: ...);
```

### 状态管理

使用 Provider 进行全局状态管理：
- 笔记列表管理
- 选中笔记状态
- 搜索和筛选状态
- 标签管理

## 待实现功能

- [ ] 图片上传和显示
- [ ] 附件管理
- [ ] 收藏功能
- [ ] 归档功能
- [ ] 导出笔记（PDF、Markdown）
- [ ] 多设备同步
- [ ] 暗黑模式
- [ ] 笔记分享
- [ ] 历史版本记录
- [ ] 自定义主题

## 性能优化建议

1. **懒加载**: 笔记列表使用 ListView.builder 实现懒加载
2. **防抖保存**: 编辑内容延迟 1 秒后自动保存
3. **数据库索引**: 为常用查询字段添加索引
4. **图片压缩**: 上传图片前进行压缩
5. **缓存策略**: 缓存常用数据减少数据库查询

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！

## 联系方式

如有问题或建议，请通过以下方式联系：
- GitHub Issues
- Email: your-email@example.com
