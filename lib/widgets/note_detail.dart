import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/notes_provider.dart';
import '../models/note.dart';
import 'rich_text_editor.dart';

class NoteDetailWidget extends StatefulWidget {
  const NoteDetailWidget({Key? key}) : super(key: key);

  @override
  State<NoteDetailWidget> createState() => _NoteDetailWidgetState();
}

class _NoteDetailWidgetState extends State<NoteDetailWidget> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  Note? _currentNote;
  bool _isEditingTitle = false;

  @override
  void dispose() {
    _titleController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, provider, child) {
        final note = provider.selectedNote;

        if (note == null) {
          return _buildEmptyState();
        }

        // 当选中的笔记变化时，更新标题控制器
        if (_currentNote?.id != note.id) {
          _currentNote = note;
          _titleController.text = note.title;
          _isEditingTitle = false;
        }

        return Column(
          children: [
            _buildHeader(context, note, provider),
            const Divider(height: 1),
            Expanded(
              child: RichTextEditorWidget(
                key: ValueKey(note.id),
                initialContent: note.content,
                onContentChanged: (content) {
                  _updateNoteContent(provider, note, content);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.note_alt_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            '选择一篇笔记开始编辑',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '或创建一篇新笔记',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Note note, NotesProvider provider) {
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题编辑区域
          Row(
            children: [
              Expanded(
                child: _isEditingTitle
                    ? TextField(
                        controller: _titleController,
                        autofocus: true,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: '输入标题',
                        ),
                        onSubmitted: (value) {
                          _saveTitle(provider, note, value);
                        },
                      )
                    : GestureDetector(
                        onTap: () {
                          setState(() {
                            _isEditingTitle = true;
                          });
                        },
                        child: Text(
                          note.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
              ),
              if (_isEditingTitle)
                IconButton(
                  icon: const Icon(Icons.check),
                  onPressed: () {
                    _saveTitle(provider, note, _titleController.text);
                  },
                ),
              IconButton(
                icon: Icon(
                  note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  color: note.isPinned ? Colors.orange : null,
                ),
                onPressed: () {
                  provider.togglePin(note.id);
                },
                tooltip: note.isPinned ? '取消置顶' : '置顶',
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () {
                  _confirmDelete(context, provider, note);
                },
                tooltip: '删除',
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 时间信息
          Text(
            '创建于 ${dateFormat.format(note.createdAt)} • 更新于 ${dateFormat.format(note.updatedAt)}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 12),

          // 标签管理
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...note.tags.map((tag) => Chip(
                    label: Text('#$tag'),
                    onDeleted: () {
                      provider.removeTagFromNote(note.id, tag);
                    },
                    deleteIcon: const Icon(Icons.close, size: 16),
                    labelStyle: const TextStyle(fontSize: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  )),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('添加标签'),
                onPressed: () {
                  _showAddTagDialog(context, provider, note);
                },
                labelStyle: const TextStyle(fontSize: 12),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _saveTitle(NotesProvider provider, Note note, String newTitle) {
    if (newTitle.trim().isEmpty) {
      newTitle = '无标题';
    }
    if (newTitle != note.title) {
      provider.updateNote(note.copyWith(title: newTitle));
    }
    setState(() {
      _isEditingTitle = false;
    });
  }

  void _updateNoteContent(NotesProvider provider, Note note, String content) {
    // 延迟保存，避免频繁写入数据库
    Future.delayed(const Duration(seconds: 1), () {
      if (content != note.content) {
        provider.updateNote(note.copyWith(content: content));
      }
    });
  }

  void _showAddTagDialog(BuildContext context, NotesProvider provider, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加标签'),
        content: TextField(
          controller: _tagController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '输入标签名称',
            prefixText: '#',
          ),
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              provider.addTagToNote(note.id, value.trim());
              _tagController.clear();
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _tagController.clear();
              Navigator.pop(context);
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              if (_tagController.text.trim().isNotEmpty) {
                provider.addTagToNote(note.id, _tagController.text.trim());
                _tagController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, NotesProvider provider, Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除笔记"${note.title}"吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteNote(note.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
