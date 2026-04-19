import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import 'add_edit_reminder_screen.dart';

class ReminderListScreen extends StatefulWidget {
  const ReminderListScreen({super.key});

  @override
  State<ReminderListScreen> createState() => _ReminderListScreenState();
}

class _ReminderListScreenState extends State<ReminderListScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('提醒列表'),
        centerTitle: true,
      ),
      body: Consumer<ReminderProvider>(
        builder: (context, provider, child) {
          final reminders = provider.reminders;
          final activeReminders = reminders.where((r) => r.isActive).toList();
          final inactiveReminders = reminders.where((r) => !r.isActive).toList();

          if (reminders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '暂无提醒',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '在记录详情中可以添加提醒',
                    style: TextStyle(
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: provider.refreshData,
            child: ListView(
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
                    return _ReminderCard(reminder: reminder, provider: provider);
                  }),
                  const SizedBox(height: 24),
                ],
                if (inactiveReminders.isNotEmpty) ...[
                  Text(
                    '已停用 (${inactiveReminders.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                  ),
                  const SizedBox(height: 8),
                  ...inactiveReminders.map((reminder) {
                    return _ReminderCard(reminder: reminder, provider: provider);
                  }),
                ],
              ],
            ),
          );
        },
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

  @override
  Widget build(BuildContext context) {
    final record = provider.getRecordById(reminder.recordId ?? -1);
    final category = record != null ? provider.getCategoryById(record.categoryId) : null;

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
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          reminder.isActive
                              ? Icons.notifications_active
                              : Icons.notifications_off,
                          color: reminder.isActive ? Colors.teal : Colors.grey,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            reminder.title,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: reminder.isActive ? null : Colors.grey,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (reminder.description != null &&
                        reminder.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        reminder.description!,
                        style: TextStyle(
                          fontSize: 13,
                          color: reminder.isActive ? Colors.grey[600] : Colors.grey[400],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        _InfoChip(
                          icon: Icons.repeat,
                          label: reminder.repeatText,
                          isActive: reminder.isActive,
                        ),
                        _InfoChip(
                          icon: Icons.access_time,
                          label: reminder.formattedStartTime,
                          isActive: reminder.isActive,
                        ),
                      ],
                    ),
                    if (category != null || record != null) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          if (category != null)
                            _CategoryChip(
                              category: category,
                              isActive: reminder.isActive,
                            ),
                          if (record != null)
                            _RecordChip(
                              recordTitle: record.title,
                              isActive: reminder.isActive,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Switch(
                value: reminder.isActive,
                onChanged: (value) {
                  provider.toggleReminderActive(reminder);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.teal.withOpacity(0.1) : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: isActive ? Colors.teal : Colors.grey,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isActive ? Colors.teal : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final Category category;
  final bool isActive;

  const _CategoryChip({
    required this.category,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? Color(category.colorValue).withOpacity(0.15)
            : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            category.icon ?? category.type.defaultIcon,
            style: const TextStyle(fontSize: 12),
          ),
          const SizedBox(width: 4),
          Text(
            category.name,
            style: TextStyle(
              fontSize: 11,
              color: isActive ? Color(category.colorValue) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordChip extends StatelessWidget {
  final String recordTitle;
  final bool isActive;

  const _RecordChip({
    required this.recordTitle,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? Colors.blue.withOpacity(0.1) : Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.description,
            size: 12,
            color: isActive ? Colors.blue : Colors.grey,
          ),
          const SizedBox(width: 4),
          Text(
            recordTitle,
            style: TextStyle(
              fontSize: 11,
              color: isActive ? Colors.blue : Colors.grey,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
