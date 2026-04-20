import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/category.dart';
import '../models/entry.dart';
import '../models/reminder.dart';
import '../providers/reminder_provider.dart';

class AddEditReminderScreen extends StatefulWidget {
  final int? recordId;
  final Reminder? reminder;
  final bool isIndependentReminder;

  const AddEditReminderScreen({
    super.key,
    this.recordId,
    this.reminder,
    this.isIndependentReminder = false,
  });

  @override
  State<AddEditReminderScreen> createState() => _AddEditReminderScreenState();
}

class _AddEditReminderScreenState extends State<AddEditReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late ReminderRepeatInterval _selectedInterval;
  late int _intervalValue;
  late DateTime _selectedDateTime;
  late bool _isActive;
  Category? _selectedCategory;
  Entry? _selectedEntry;
  bool _isSaving = false;

  bool get _isCreatingIndependentReminder =>
      widget.isIndependentReminder || widget.reminder?.recordId == null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.reminder?.title ?? '');
    _descriptionController = TextEditingController(text: widget.reminder?.description ?? '');
    _selectedInterval = widget.reminder?.repeatInterval ?? ReminderRepeatInterval.days;
    _intervalValue = widget.reminder?.repeatValue ?? 1;
    _selectedDateTime = widget.reminder?.startTime ?? DateTime.now().add(const Duration(hours: 1));
    _isActive = widget.reminder?.isActive ?? true;
    
    final provider = Provider.of<ReminderProvider>(context, listen: false);
    
    if (widget.reminder?.recordId != null) {
      _selectedEntry = provider.getRecordById(widget.reminder!.recordId!);
      if (_selectedEntry != null) {
        _selectedCategory = provider.getCategoryById(_selectedEntry!.categoryId);
      }
    } else if (widget.reminder?.categoryId != null) {
      _selectedCategory = provider.getCategoryById(widget.reminder!.categoryId!);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.reminder == null 
            ? (_isCreatingIndependentReminder ? '添加周期提醒' : '添加提醒')
            : '编辑提醒'),
        actions: [
          if (widget.reminder != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                _showDeleteConfirmDialog();
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_isCreatingIndependentReminder) ...[
              const Text(
                '选择分类（可选）',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              _buildCategorySelector(),
              const SizedBox(height: 24),
            ],
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '提醒标题 *',
                hintText: '例如：浇水、吃药、喂食',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '请输入提醒标题';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: '提醒内容',
                hintText: '请输入详细提醒内容（可选）',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            Text(
              '首次提醒时间',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _buildDateTimePicker(),
            const SizedBox(height: 24),
            Text(
              '重复周期',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _buildRepeatSection(),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('启用提醒'),
              subtitle: const Text('关闭后将不会收到该提醒'),
              value: _isActive,
              onChanged: (value) {
                setState(() {
                  _isActive = value;
                });
              },
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : _saveReminder,
        icon: _isSaving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save),
        label: Text(widget.reminder == null ? '保存' : '更新'),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Consumer<ReminderProvider>(
      builder: (context, provider, child) {
        final categories = provider.categories;
        final entries = _selectedCategory != null
            ? provider.getRecordsByCategory(_selectedCategory!.id!)
            : <Entry>[];

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '选择分类（可选）',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  '步骤1：选择二级分类（如"绿植"）',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 8),
                if (categories.isEmpty)
                  const Center(child: Text('暂无分类，请先在分类管理中添加分类'))
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildCategoryChip(null, '不绑定分类'),
                      ...categories.map((category) => _buildCategoryChip(category, category.name)),
                    ],
                  ),
                if (_selectedCategory != null) ...[
                  const SizedBox(height: 24),
                  const Text(
                    '步骤2：选择三级条目（可选，如"浇水"）',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  if (entries.isEmpty)
                    Center(
                      child: Text(
                        '该分类下暂无条目，请先添加条目',
                        style: TextStyle(color: Colors.grey[500]),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildEntryChip(null, '仅绑定到二级分类'),
                        ...entries.map((entry) => _buildEntryChip(entry)),
                      ],
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryChip(Category? category, String label) {
    final isSelected = _selectedCategory == category && _selectedEntry == null;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = category;
          _selectedEntry = null;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (category != null ? Color(category.colorValue) : Colors.teal)
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(
                  color: category != null ? Color(category.colorValue) : Colors.teal,
                  width: 2,
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (category != null) ...[
              Text(category.icon ?? category.type.defaultIcon),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryChip(Entry? entry, [String? label]) {
    final isSelected = _selectedEntry == entry;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedEntry = entry;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.teal
              : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(
                  color: Colors.teal,
                  width: 2,
                )
              : null,
        ),
        child: Text(
          entry != null ? entry.title : (label ?? ''),
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimePicker() {
    return Card(
      child: InkWell(
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: _selectedDateTime,
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
          );

          if (date == null) return;

          if (mounted) {
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
            );

            if (time == null) return;

            setState(() {
              _selectedDateTime = DateTime(
                date.year,
                date.month,
                date.day,
                time.hour,
                time.minute,
              );
            });
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, color: Colors.teal),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '选择日期和时间',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('yyyy-MM-dd HH:mm').format(_selectedDateTime),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRepeatSection() {
    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text('每'),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: TextFormField(
                    initialValue: _intervalValue.toString(),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final intValue = int.tryParse(value);
                      if (intValue != null && intValue > 0) {
                        _intervalValue = intValue;
                      }
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '必填';
                      }
                      final intValue = int.tryParse(value);
                      if (intValue == null || intValue <= 0) {
                        return '必须大于0';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<ReminderRepeatInterval>(
                    value: _selectedInterval,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      isDense: true,
                    ),
                    items: ReminderRepeatInterval.values.map((interval) {
                      return DropdownMenuItem(
                        value: interval,
                        child: Text(interval.displayName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedInterval = value;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '提醒将${_getRepeatDescription()}',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  String _getRepeatDescription() {
    switch (_selectedInterval) {
      case ReminderRepeatInterval.minutes:
        return '每$_intervalValue分钟重复一次';
      case ReminderRepeatInterval.hours:
        return '每$_intervalValue小时重复一次';
      case ReminderRepeatInterval.days:
        return '每$_intervalValue天重复一次';
      case ReminderRepeatInterval.weeks:
        return '每$_intervalValue周重复一次';
      case ReminderRepeatInterval.months:
        return '每$_intervalValue月重复一次';
      case ReminderRepeatInterval.years:
        return '每$_intervalValue年重复一次';
    }
  }

  Future<void> _saveReminder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final provider = Provider.of<ReminderProvider>(context, listen: false);

      int? recordId;
      int? categoryId;

      if (_isCreatingIndependentReminder) {
        if (_selectedEntry != null) {
          recordId = _selectedEntry!.id;
          categoryId = _selectedEntry!.categoryId;
        } else if (_selectedCategory != null) {
          recordId = null;
          categoryId = _selectedCategory!.id;
        } else {
          recordId = null;
          categoryId = null;
        }
      } else {
        recordId = widget.recordId;
        categoryId = _selectedCategory?.id;
      }

      if (widget.reminder != null) {
        final updatedReminder = widget.reminder!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
          startTime: _selectedDateTime,
          repeatInterval: _selectedInterval,
          repeatValue: _intervalValue,
          isActive: _isActive,
          categoryId: categoryId,
          recordId: recordId,
        );

        await provider.updateReminder(updatedReminder);
      } else {
        final newReminder = Reminder(
          recordId: recordId,
          categoryId: categoryId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
          startTime: _selectedDateTime,
          repeatInterval: _selectedInterval,
          repeatValue: _intervalValue,
          isActive: _isActive,
          createdAt: DateTime.now(),
        );

        await provider.addReminder(newReminder);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.reminder == null ? '提醒已添加' : '提醒已更新'),
            backgroundColor: Colors.teal,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败：$e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('确认删除'),
          content: const Text('确定要删除这个提醒吗？'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                final provider = Provider.of<ReminderProvider>(context, listen: false);
                provider.deleteReminder(widget.reminder!.id!);
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text(
                '删除',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}
