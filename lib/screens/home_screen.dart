import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/entry.dart';
import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import 'add_edit_record_screen.dart';
import 'add_edit_reminder_screen.dart';
import 'category_management_screen.dart';
import 'record_list_screen.dart';
import 'reminder_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<CategoryType> _tabTypes = [
    CategoryType.plant,
    CategoryType.animal,
    CategoryType.person,
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
    });
  }

  void _showAddRecordDialog() {
    final currentType = _tabTypes[_tabController.index];
    final provider = Provider.of<ReminderProvider>(context, listen: false);
    final categories = provider.getCategoriesByType(currentType);

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('暂无${currentType.displayName}分类，请先添加分类'),
          action: SnackBarAction(
            label: '添加分类',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoryManagementScreen(),
                ),
              );
            },
          ),
        ),
      );
      return;
    }

    if (categories.length == 1) {
      _navigateToAddRecord(categories.first);
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('选择${currentType.displayName}分类'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return ListTile(
                leading: Text(
                  category.icon ?? category.type.defaultIcon,
                  style: const TextStyle(fontSize: 24),
                ),
                title: Text(category.name),
                onTap: () {
                  Navigator.pop(dialogContext);
                  _navigateToAddRecord(category);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
        ],
      ),
    );
  }

  void _navigateToAddRecord(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditRecordScreen(
          categoryId: category.id!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isReminderTab = _selectedIndex == 1;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('周期提醒助手'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoryManagementScreen(),
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: isReminderTab
              ? const Size.fromHeight(64)
              : const Size.fromHeight(112),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: isReminderTab ? '搜索提醒...' : '搜索记录...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: _clearSearch,
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  ),
                ),
              ),
              if (!isReminderTab)
                TabBar(
                  controller: _tabController,
                  isScrollable: false,
                  labelColor: Theme.of(context).primaryColor,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: Theme.of(context).primaryColor,
                  indicatorWeight: 3,
                  tabs: [
                    _buildTab(CategoryType.plant),
                    _buildTab(CategoryType.animal),
                    _buildTab(CategoryType.person),
                  ],
                ),
              if (isReminderTab)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: const Text(
                    '提醒列表',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      body: _selectedIndex == 0
          ? _buildCategoriesTabView()
          : ReminderListScreen(searchQuery: _searchQuery),
      floatingActionButton: _selectedIndex == 0 && _searchQuery.isEmpty
          ? FloatingActionButton(
              onPressed: _showAddRecordDialog,
              child: const Icon(Icons.add),
            )
          : _selectedIndex == 1 && _searchQuery.isEmpty
              ? FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddEditReminderScreen(
                          isIndependentReminder: true,
                        ),
                      ),
                    );
                  },
                  child: const Icon(Icons.add),
                )
              : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: '分类',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: '提醒',
          ),
        ],
      ),
    );
  }

  Tab _buildTab(CategoryType type) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(type.defaultIcon),
          const SizedBox(width: 8),
          Text(type.displayName),
        ],
      ),
    );
  }

  Widget _buildCategoriesTabView() {
    return Consumer<ReminderProvider>(
      builder: (context, provider, child) {
        return TabBarView(
          controller: _tabController,
          children: _tabTypes.map((type) {
            return _CategoryTabContent(
              categoryType: type,
              searchQuery: _searchQuery,
            );
          }).toList(),
        );
      },
    );
  }
}

class _CategoryTabContent extends StatelessWidget {
  final CategoryType categoryType;
  final String searchQuery;

  const _CategoryTabContent({
    required this.categoryType,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ReminderProvider>(
      builder: (context, provider, child) {
        final categories = provider.getCategoriesByType(categoryType);
        
        List<Entry> allRecords = [];
        for (var category in categories) {
          final records = provider.getRecordsByCategory(category.id!);
          allRecords.addAll(records);
        }

        if (searchQuery.isNotEmpty) {
          allRecords = allRecords.where((record) {
            final titleLower = record.title.toLowerCase();
            final descLower = record.description?.toLowerCase() ?? '';
            final queryLower = searchQuery.toLowerCase();
            return titleLower.contains(queryLower) || descLower.contains(queryLower);
          }).toList();
        }

        return RefreshIndicator(
          onRefresh: provider.refreshData,
          child: allRecords.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: allRecords.length,
                  itemBuilder: (context, index) {
                    final record = allRecords[index];
                    final category = provider.getCategoryById(record.categoryId);
                    final reminders = provider.getRemindersByRecord(record.id!);
                    
                    return _RecordListItem(
                      record: record,
                      category: category,
                      reminders: reminders,
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            searchQuery.isNotEmpty ? Icons.search_off : Icons.inbox,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            searchQuery.isNotEmpty ? '未找到匹配的记录' : '暂无记录',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          if (!searchQuery.isNotEmpty)
            Column(
              children: [
                Text(
                  '点击右下角 + 按钮添加记录',
                  style: TextStyle(
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '或点击右上角设置管理分类',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RecordListItem extends StatelessWidget {
  final Entry record;
  final Category? category;
  final List<Reminder> reminders;

  const _RecordListItem({
    required this.record,
    required this.category,
    required this.reminders,
  });

  Reminder? _getNextReminder() {
    final activeReminders = reminders.where((r) => r.isActive).toList();
    if (activeReminders.isEmpty) return null;
    
    final now = DateTime.now();
    Reminder? nextReminder;
    DateTime? nextTriggerTime;

    for (var reminder in activeReminders) {
      DateTime triggerTime = reminder.startTime;
      while (triggerTime.isBefore(now)) {
        triggerTime = triggerTime.add(reminder.repeatDuration);
      }
      
      if (nextTriggerTime == null || triggerTime.isBefore(nextTriggerTime)) {
        nextTriggerTime = triggerTime;
        nextReminder = reminder;
      }
    }
    
    return nextReminder;
  }

  Reminder? _getLastTriggeredReminder() {
    final triggeredReminders = reminders.where((r) => r.lastTriggered != null).toList();
    if (triggeredReminders.isEmpty) return null;
    
    triggeredReminders.sort((a, b) => b.lastTriggered!.compareTo(a.lastTriggered!));
    return triggeredReminders.first;
  }

  DateTime? _calculateNextTriggerTime(Reminder reminder) {
    final now = DateTime.now();
    DateTime triggerTime = reminder.startTime;
    
    while (triggerTime.isBefore(now)) {
      triggerTime = triggerTime.add(reminder.repeatDuration);
    }
    
    return triggerTime;
  }

  @override
  Widget build(BuildContext context) {
    final nextReminder = _getNextReminder();
    final lastReminder = _getLastTriggeredReminder();
    final nextTriggerTime = nextReminder != null ? _calculateNextTriggerTime(nextReminder) : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          if (category != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RecordListScreen(category: category!),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _ThumbnailImage(
                imagePath: record.imagePath,
                size: 100,
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _buildTitleColumn(),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _buildNextReminderColumn(nextReminder, nextTriggerTime),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _buildLastReminderColumn(lastReminder),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitleColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Text(
              category?.icon ?? '',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                record.title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        if (record.description != null && record.description!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              record.description!,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }

  Widget _buildNextReminderColumn(Reminder? reminder, DateTime? triggerTime) {
    if (reminder == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '无待办提醒',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[500],
            ),
          ),
        ],
      );
    }

    const color = Color(0xFF009688);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            Icon(
              Icons.alarm,
              size: 14,
              color: color,
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Text(
                reminder.title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          reminder.repeatText,
          style: TextStyle(
            fontSize: 11,
            color: color.withValues(alpha: 0.8),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          _formatDateTime(triggerTime),
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildLastReminderColumn(Reminder? reminder) {
    if (reminder == null || reminder.lastTriggered == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '无历史记录',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[500],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            const Icon(
              Icons.history,
              size: 14,
              color: Colors.grey,
            ),
            const SizedBox(width: 2),
            Expanded(
              child: Text(
                reminder.title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _formatDateTime(reminder.lastTriggered),
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '未知';
    return DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
  }
}

class _ThumbnailImage extends StatelessWidget {
  final String? imagePath;
  final double size;

  const _ThumbnailImage({
    this.imagePath,
    this.size = 80,
  });

  bool _isWebUrl(String path) {
    return path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('blob:');
  }

  @override
  Widget build(BuildContext context) {
    if (imagePath == null || imagePath!.isEmpty) {
      return _buildPlaceholder();
    }

    if (_isWebUrl(imagePath!)) {
      return _buildNetworkImage(imagePath!);
    }

    return _buildFileImage(imagePath!);
  }

  Widget _buildPlaceholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.image,
        size: size * 0.4,
        color: Colors.grey[400],
      ),
    );
  }

  Widget _buildNetworkImage(String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorPlaceholder();
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: SizedBox(
                width: size * 0.3,
                height: size * 0.3,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFileImage(String path) {
    try {
      final file = File(path);
      if (!file.existsSync()) {
        return _buildErrorPlaceholder();
      }

      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          file,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildErrorPlaceholder();
          },
        ),
      );
    } catch (e) {
      return _buildErrorPlaceholder();
    }
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.broken_image,
        size: size * 0.4,
        color: Colors.grey[400],
      ),
    );
  }
}
