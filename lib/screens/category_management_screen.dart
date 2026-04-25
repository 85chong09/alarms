import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../providers/reminder_provider.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('分类管理'),
      ),
      body: Consumer<ReminderProvider>(
        builder: (context, provider, child) {
          final plantCategories = provider.getCategoriesByType(CategoryType.plant);
          final animalCategories = provider.getCategoriesByType(CategoryType.animal);
          final personCategories = provider.getCategoriesByType(CategoryType.person);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildCategoryTypeSection(
                context,
                '植物分类',
                CategoryType.plant,
                plantCategories,
              ),
              const SizedBox(height: 24),
              _buildCategoryTypeSection(
                context,
                '动物分类',
                CategoryType.animal,
                animalCategories,
              ),
              const SizedBox(height: 24),
              _buildCategoryTypeSection(
                context,
                '人物分类',
                CategoryType.person,
                personCategories,
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddCategoryDialog(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildCategoryTypeSection(
    BuildContext context,
    String title,
    CategoryType type,
    List<Category> categories,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        if (categories.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: Text('暂无分类，点击右下角按钮添加')),
            ),
          )
        else
          ...categories.map((category) => _CategoryListItem(category: category)),
      ],
    );
  }

  void _showAddCategoryDialog(BuildContext context, {Category? category}) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return _AddEditCategoryDialog(existingCategory: category);
      },
    );
  }
}

class _CategoryListItem extends StatelessWidget {
  final Category category;

  const _CategoryListItem({required this.category});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Color(category.colorValue).withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              category.icon ?? category.type.defaultIcon,
              style: const TextStyle(fontSize: 24),
            ),
          ),
        ),
        title: Text(category.name),
        subtitle: Text(category.type.displayName),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                _showEditCategoryDialog(context);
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

  void _showEditCategoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return _AddEditCategoryDialog(existingCategory: category);
      },
    );
  }

  void _showDeleteConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('确认删除'),
          content: Text('确定要删除分类"${category.name}"吗？该分类下的所有记录也将被删除。'),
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
                provider.deleteCategory(category.id!);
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

class _AddEditCategoryDialog extends StatefulWidget {
  final Category? existingCategory;

  const _AddEditCategoryDialog({this.existingCategory});

  @override
  State<_AddEditCategoryDialog> createState() => _AddEditCategoryDialogState();
}

class _AddEditCategoryDialogState extends State<_AddEditCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _iconController;
  late CategoryType _selectedType;
  late int _selectedColor;

  final List<Color> _availableColors = [
    Colors.teal,
    Colors.green,
    Colors.blue,
    Colors.purple,
    Colors.pink,
    Colors.orange,
    Colors.amber,
    Colors.red,
    Colors.cyan,
    Colors.indigo,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingCategory?.name ?? '');
    _iconController = TextEditingController(text: widget.existingCategory?.icon ?? '');
    _selectedType = widget.existingCategory?.type ?? CategoryType.plant;
    _selectedColor = widget.existingCategory?.colorValue ?? _availableColors.first.value;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existingCategory == null ? '添加分类' : '编辑分类'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '分类名称',
                  hintText: '例如：绿植、宠物、家人',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入分类名称';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _iconController,
                decoration: const InputDecoration(
                  labelText: '图标（emoji）',
                  hintText: '例如：🌱 🐕 👤',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<CategoryType>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: '分类类型',
                ),
                items: CategoryType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text('${type.displayName} ${type.defaultIcon}'),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedType = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('选择颜色：'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _availableColors.map((color) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedColor = color.value;
                            });
                          },
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: _selectedColor == color.value
                                  ? Border.all(color: Colors.black, width: 2)
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              _saveCategory();
            }
          },
          child: const Text('保存'),
        ),
      ],
    );
  }

  void _saveCategory() {
    final provider = Provider.of<ReminderProvider>(context, listen: false);

    final category = Category(
      id: widget.existingCategory?.id,
      name: _nameController.text.trim(),
      type: _selectedType,
      icon: _iconController.text.trim().isNotEmpty
          ? _iconController.text.trim()
          : null,
      colorValue: _selectedColor,
    );

    if (widget.existingCategory == null) {
      provider.addCategory(category);
    } else {
      provider.updateCategory(category);
    }

    Navigator.pop(context);
  }
}
