import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/record.dart';
import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import 'add_edit_reminder_screen.dart';

class AddEditRecordScreen extends StatefulWidget {
  final int categoryId;
  final Record? record;

  const AddEditRecordScreen({
    super.key,
    required this.categoryId,
    this.record,
  });

  @override
  State<AddEditRecordScreen> createState() => _AddEditRecordScreenState();
}

class _AddEditRecordScreenState extends State<AddEditRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  String? _imagePath;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.record?.title ?? '');
    _descriptionController = TextEditingController(text: widget.record?.description ?? '');
    _imagePath = widget.record?.imagePath;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ReminderProvider>(context, listen: false);
    final reminders = widget.record != null
        ? provider.getRemindersByRecord(widget.record!.id!)
        : <Reminder>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.record == null ? '添加记录' : '编辑记录'),
        actions: [
          if (widget.record != null)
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
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: '标题 *',
                hintText: '请输入记录标题',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '请输入标题';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: '描述',
                hintText: '请输入详细描述（可选）',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 5,
              minLines: 3,
            ),
            const SizedBox(height: 24),
            Text(
              '图片',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _buildImageSection(),
            if (widget.record != null) ...[
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '提醒设置',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddEditReminderScreen(
                            recordId: widget.record!.id,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('添加提醒'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (reminders.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: Text('暂无提醒')),
                  ),
                )
              else
                ...reminders.map((reminder) => _ReminderListItem(reminder: reminder)),
            ],
            const SizedBox(height: 100),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isSaving ? null : _saveRecord,
        icon: _isSaving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save),
        label: Text(widget.record == null ? '保存' : '更新'),
      ),
    );
  }

  Widget _buildImageSection() {
    final provider = Provider.of<ReminderProvider>(context, listen: false);

    return Column(
      children: [
        if (_imagePath != null && _imagePath!.isNotEmpty)
          Stack(
            alignment: Alignment.topRight,
            children: [
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildImage(_imagePath!),
                ),
              ),
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _imagePath = null;
                  });
                },
              ),
            ],
          )
        else
          Card(
            child: SizedBox(
              height: 150,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '暂无图片',
                      style: TextStyle(color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final imagePath = await provider.pickImage();
                  if (imagePath != null) {
                    setState(() {
                      _imagePath = imagePath;
                    });
                  }
                },
                icon: const Icon(Icons.photo_library),
                label: const Text('从相册选择'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () async {
                  final imagePath = await provider.takePhoto();
                  if (imagePath != null) {
                    setState(() {
                      _imagePath = imagePath;
                    });
                  }
                },
                icon: const Icon(Icons.camera_alt),
                label: const Text('拍照'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImage(String path) {
    bool isWebUrl = path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('blob:');

    if (isWebUrl) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildImageErrorPlaceholder();
        },
      );
    }

    try {
      final file = File(path);
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildImageErrorPlaceholder();
        },
      );
    } catch (e) {
      return _buildImageErrorPlaceholder();
    }
  }

  Widget _buildImageErrorPlaceholder() {
    return Container(
      color: Colors.grey[200],
      child: Center(
        child: Icon(
          Icons.broken_image,
          size: 48,
          color: Colors.grey[400],
        ),
      ),
    );
  }

  Future<void> _saveRecord() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final provider = Provider.of<ReminderProvider>(context, listen: false);

      if (widget.record != null) {
        if (widget.record!.imagePath != null &&
            widget.record!.imagePath != _imagePath) {
          await provider.deleteImage(widget.record!.imagePath);
        }

        final updatedRecord = widget.record!.copyWith(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
          imagePath: _imagePath,
        );

        await provider.updateRecord(updatedRecord);
      } else {
        final newRecord = Record(
          categoryId: widget.categoryId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim().isNotEmpty
              ? _descriptionController.text.trim()
              : null,
          imagePath: _imagePath,
          createdAt: DateTime.now(),
        );

        await provider.addRecord(newRecord);
      }

      if (mounted) {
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
          content: const Text('确定要删除这条记录吗？相关的提醒也将被删除。'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                final provider = Provider.of<ReminderProvider>(context, listen: false);
                await provider.deleteRecord(widget.record!.id!);
                if (mounted) {
                  Navigator.pop(dialogContext);
                  Navigator.pop(context);
                }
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

class _ReminderListItem extends StatelessWidget {
  final Reminder reminder;

  const _ReminderListItem({required this.reminder});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          reminder.isActive ? Icons.notifications_active : Icons.notifications_off,
          color: reminder.isActive ? Colors.teal : Colors.grey,
        ),
        title: Text(reminder.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reminder.repeatText),
            Text(
              reminder.formattedStartTime,
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: reminder.isActive,
              onChanged: (value) {
                final provider = Provider.of<ReminderProvider>(context, listen: false);
                provider.toggleReminderActive(reminder);
              },
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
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
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                _showDeleteConfirmDialog(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context) {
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
                provider.deleteReminder(reminder.id!);
                Navigator.pop(dialogContext);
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
