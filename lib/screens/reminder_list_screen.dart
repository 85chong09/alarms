import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/entry.dart';
import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import 'add_edit_reminder_screen.dart';

class ReminderListScreen extends StatefulWidget {
  final String searchQuery;

  const ReminderListScreen({
    super.key,
    this.searchQuery = '',
  });

  @override
  State<ReminderListScreen> createState() => _ReminderListScreenState();
}

class _ReminderListScreenState extends State<ReminderListScreen> {
  int? _selectedCategoryId;
  bool _showOnlyActive = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ReminderProvider>(
        builder: (context, provider, child) {
          final allReminders = provider.reminders;
          
          var filteredReminders = allReminders;
          
          if (widget.searchQuery.isNotEmpty) {
            final queryLower = widget.searchQuery.toLowerCase();
            filteredReminders = filteredReminders.where((r) {
              if (r.title.toLowerCase().contains(queryLower)) return true;
              if (r.description?.toLowerCase().contains(queryLower) ?? false) return true;
              
              if (r.recordId != null) {
                final record = provider.getRecordById(r.recordId!);
                if (record != null) {
                  if (record.title.toLowerCase().contains(queryLower)) return true;
                  if (record.description?.toLowerCase().contains(queryLower) ?? false) return true;
                }
              }
              
              if (r.categoryId != null) {
                final category = provider.getCategoryById(r.categoryId!);
                if (category != null && category.name.toLowerCase().contains(queryLower)) {
                  return true;
                }
              }
              
              return false;
            }).toList();
          }
          
          if (_selectedCategoryId != null) {
            filteredReminders = filteredReminders.where((r) {
              if (r.categoryId == _selectedCategoryId) return true;
              if (r.recordId != null) {
                final record = provider.getRecordById(r.recordId!);
                if (record != null && record.categoryId == _selectedCategoryId) {
                  return true;
                }
              }
              return false;
            }).toList();
          }
          
          if (_showOnlyActive) {
            filteredReminders = filteredReminders.where((r) => r.isActive).toList();
          }

          final activeReminders = filteredReminders.where((r) => r.isActive).toList();
          final inactiveReminders = filteredReminders.where((r) => !r.isActive).toList();

          return Column(
            children: [
              _buildFilterSection(provider),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: provider.refreshData,
                  child: filteredReminders.isEmpty
                      ? _buildEmptyState()
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            if (activeReminders.isNotEmpty) ...[
                              Text(
                                '活动提醒 (${activeReminders.length})',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              ...activeReminders.map((reminder) {
                                return _ReminderCard(
                                  reminder: reminder,
                                  provider: provider,
                                );
                              }),
                              const SizedBox(height: 24),
                            ],
                            if (!_showOnlyActive && inactiveReminders.isNotEmpty) ...[
                              Text(
                                '已停用 (${inactiveReminders.length})',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              ...inactiveReminders.map((reminder) {
                                return _ReminderCard(
                                  reminder: reminder,
                                  provider: provider,
                                );
                              }),
                            ],
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterSection(ReminderProvider provider) {
    final categories = provider.categories;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '筛选分类',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int?>(
                          value: _selectedCategoryId,
                          isExpanded: true,
                          hint: const Text('全部分类'),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('全部分类'),
                            ),
                            ...categories.map((category) {
                              return DropdownMenuItem<int?>(
                                value: category.id,
                                child: Row(
                                  children: [
                                    Text(category.icon ?? category.type.defaultIcon),
                                    const SizedBox(width: 8),
                                    Text(category.name),
                                  ],
                                ),
                              );
                            }),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedCategoryId = value;
                            });
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '状态',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Switch(
                    value: _showOnlyActive,
                    onChanged: (value) {
                      setState(() {
                        _showOnlyActive = value;
                      });
                    },
                    activeColor: Colors.teal,
                  ),
                  Text(
                    _showOnlyActive ? '仅活动' : '全部',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            widget.searchQuery.isNotEmpty ? Icons.search_off : Icons.notifications_none,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            widget.searchQuery.isNotEmpty ? '未找到匹配的提醒' : '暂无提醒',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          if (widget.searchQuery.isEmpty)
            Text(
              '点击右下角按钮添加新提醒',
              style: TextStyle(
                color: Colors.grey[500],
              ),
            ),
        ],
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final ReminderProvider provider;

  const _ReminderCard({
    required this.reminder,
    required this.provider,
  });

  Reminder? _getNextReminder() {
    if (!reminder.isActive) return null;
    return reminder;
  }

  Reminder? _getLastTriggeredReminder() {
    if (reminder.lastTriggered == null) return null;
    return reminder;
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
    final record = provider.getRecordById(reminder.recordId ?? -1);
    final Category? category;
    
    if (reminder.categoryId != null) {
      category = provider.getCategoryById(reminder.categoryId!);
    } else if (record != null) {
      category = provider.getCategoryById(record.categoryId);
    } else {
      category = null;
    }

    final nextReminder = _getNextReminder();
    final lastReminder = _getLastTriggeredReminder();
    final nextTriggerTime = nextReminder != null ? _calculateNextTriggerTime(nextReminder) : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: reminder.isActive ? null : Colors.grey[50],
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditReminderScreen(
                recordId: reminder.recordId,
                reminder: reminder,
                isIndependentReminder: reminder.recordId == null,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildIcon(),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: _buildTitleColumn(category, record),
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
              const SizedBox(width: 8),
              _buildSwitch(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: reminder.isActive
            ? Colors.teal.withOpacity(0.1)
            : Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        reminder.isActive ? Icons.notifications_active : Icons.notifications_off,
        color: reminder.isActive ? Colors.teal : Colors.grey,
        size: 28,
      ),
    );
  }

  Widget _buildTitleColumn(Category? category, Entry? record) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          children: [
            if (category != null) ...[
              Text(
                category.icon ?? category.type.defaultIcon,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Text(
                reminder.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: reminder.isActive ? null : Colors.grey,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        if (reminder.description != null && reminder.description!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              reminder.description!,
              style: TextStyle(
                fontSize: 11,
                color: reminder.isActive ? Colors.grey[600] : Colors.grey[400],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (record != null || reminder.isIndependentReminder)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Icon(
                  reminder.isIndependentReminder ? Icons.alarm : Icons.description,
                  size: 12,
                  color: Colors.grey[500],
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    reminder.isIndependentReminder ? '独立提醒' : (record?.title ?? ''),
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildNextReminderColumn(Reminder? reminder, DateTime? triggerTime) {
    if (reminder == null || !reminder.isActive) {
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
                reminder.repeatText,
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
                '已触发',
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

  Widget _buildSwitch() {
    return Switch(
      value: reminder.isActive,
      onChanged: (value) {
        provider.toggleReminderActive(reminder);
      },
      activeColor: Colors.teal,
    );
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '未知';
    return DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
  }
}
