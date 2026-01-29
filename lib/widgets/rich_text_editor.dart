import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'dart:convert';

class RichTextEditorWidget extends StatefulWidget {
  final String initialContent;
  final Function(String content) onContentChanged;
  final bool readOnly;

  const RichTextEditorWidget({
    Key? key,
    required this.initialContent,
    required this.onContentChanged,
    this.readOnly = false,
  }) : super(key: key);

  @override
  State<RichTextEditorWidget> createState() => _RichTextEditorWidgetState();
}

class _RichTextEditorWidgetState extends State<RichTextEditorWidget> {
  late QuillController _controller;
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  void _initializeController() {
    try {
      final doc = Document.fromJson(jsonDecode(widget.initialContent));
      _controller = QuillController(
        document: doc,
        selection: const TextSelection.collapsed(offset: 0),
      );
    } catch (e) {
      // 如果解析失败，使用空文档
      _controller = QuillController.basic();
    }

    // 监听内容变化
    _controller.addListener(_onContentChanged);
  }

  void _onContentChanged() {
    final json = jsonEncode(_controller.document.toDelta().toJson());
    widget.onContentChanged(json);
  }

  @override
  void didUpdateWidget(RichTextEditorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialContent != oldWidget.initialContent) {
      _controller.removeListener(_onContentChanged);
      _controller.dispose();
      _initializeController();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onContentChanged);
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (!widget.readOnly) _buildToolbar(),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: QuillEditor.basic(
              controller: _controller,
              focusNode: _focusNode,
              scrollController: _scrollController,
              config: QuillEditorConfig(
                padding: EdgeInsets.zero,
                placeholder: '开始输入笔记内容...',
                // readOnly: widget.readOnly,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToolbar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[100],
        border: Border(
          bottom: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: QuillSimpleToolbar(
          controller: _controller,
          config: const QuillSimpleToolbarConfig(
            showBoldButton: true,
            showItalicButton: true,
            showUnderLineButton: true,
            showStrikeThrough: true,
            showColorButton: true,
            showBackgroundColorButton: true,
            showClearFormat: true,
            showAlignmentButtons: false,
            showHeaderStyle: true,
            showListBullets: true,
            showListNumbers: true,
            showCodeBlock: true,
            showQuote: true,
            showIndent: true,
            showLink: true,
            showUndo: true,
            showRedo: true,
            showFontFamily: false,
            showFontSize: false,
            showInlineCode: true,
            multiRowsDisplay: false,
          ),
        ),
      ),
    );
  }
}