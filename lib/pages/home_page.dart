import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notes_provider.dart';
import '../widgets/sidebar.dart';
import '../widgets/notes_list.dart';
import '../widgets/note_detail.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // 加载笔记数据
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotesProvider>().loadNotes();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // 左侧导航栏
          const SidebarWidget(),
          
          // 中间笔记列表
          const NotesListWidget(),
          
          // 右侧笔记详情/编辑器
          Expanded(
            child: Container(
              color: Colors.white,
              child: const NoteDetailWidget(),
            ),
          ),
        ],
      ),
    );
  }
}
