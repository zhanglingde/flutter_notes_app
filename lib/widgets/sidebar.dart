import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notes_provider.dart';

class SidebarWidget extends StatelessWidget {
  const SidebarWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          right: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          _buildStats(context),
          const Divider(height: 1),
          _buildNavigationList(context),
          const Divider(height: 1),
          _buildTagsList(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const Icon(Icons.note_alt, color: Colors.blue, size: 28),
          const SizedBox(width: 12),
          const Text(
            '闪念笔记',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.add, size: 24),
            onPressed: () {
              context.read<NotesProvider>().createNote();
            },
            tooltip: '新建笔记',
          ),
        ],
      ),
    );
  }

  Widget _buildStats(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('笔记', provider.totalNotes.toString()),
              _buildStatItem('标签', provider.totalTags.toString()),
              _buildStatItem('字数', '${(provider.totalWords / 10000).toStringAsFixed(1)}w'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildNavigationList(BuildContext context) {
    return Consumer<NotesProvider>(
      builder: (context, provider, child) {
        return Column(
          children: [
            _buildNavItem(
              context,
              icon: Icons.description,
              title: '全部',
              isSelected: provider.selectedTag == null,
              onTap: () {
                provider.selectTag(null);
              },
            ),
            _buildNavItem(
              context,
              icon: Icons.push_pin,
              title: '置顶',
              onTap: () {
                // TODO: 实现置顶筛选
              },
            ),
            _buildNavItem(
              context,
              icon: Icons.attach_file,
              title: '附件',
              onTap: () {
                // TODO: 实现附件筛选
              },
            ),
            _buildNavItem(
              context,
              icon: Icons.star,
              title: '收藏',
              onTap: () {
                // TODO: 实现收藏筛选
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? Colors.green[100] : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected ? Colors.green[700] : Colors.grey[700],
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? Colors.green[700] : Colors.grey[800],
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTagsList(BuildContext context) {
    return Expanded(
      child: Consumer<NotesProvider>(
        builder: (context, provider, child) {
          if (provider.tags.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '暂无标签',
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.label, size: 16),
                    const SizedBox(width: 8),
                    const Text(
                      '标签',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: provider.tags.length,
                  itemBuilder: (context, index) {
                    final tag = provider.tags[index];
                    final isSelected = provider.selectedTag == tag;

                    return Material(
                      color: isSelected ? Colors.blue[50] : Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          provider.selectTag(isSelected ? null : tag);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 24),
                              Text(
                                '# $tag',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isSelected ? Colors.blue[700] : Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
