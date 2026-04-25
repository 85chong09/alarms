import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:lifecycle_reminder/main.dart';
import 'package:lifecycle_reminder/models/category.dart';
import 'package:lifecycle_reminder/models/record.dart';
import 'package:lifecycle_reminder/models/reminder.dart';
import 'package:lifecycle_reminder/providers/reminder_provider.dart';
import 'package:lifecycle_reminder/services/storage_service.dart';

class MockStorageService implements StorageService {
  final List<Category> _categories = [];
  final List<Record> _records = [];
  final List<Reminder> _reminders = [];
  int _nextCategoryId = 1;
  int _nextRecordId = 1;
  int _nextReminderId = 1;

  @override
  Future<void> init() async {
    _categories.addAll([
      Category(
        id: _nextCategoryId++,
        name: '绿植',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      ),
      Category(
        id: _nextCategoryId++,
        name: '花卉',
        type: CategoryType.plant,
        icon: '🌸',
        colorValue: 0xFFE91E63,
      ),
      Category(
        id: _nextCategoryId++,
        name: '宠物',
        type: CategoryType.animal,
        icon: '🐕',
        colorValue: 0xFFFF9800,
      ),
      Category(
        id: _nextCategoryId++,
        name: '家人',
        type: CategoryType.person,
        icon: '👨‍👩‍👧',
        colorValue: 0xFF2196F3,
      ),
      Category(
        id: _nextCategoryId++,
        name: '自己',
        type: CategoryType.person,
        icon: '🧑',
        colorValue: 0xFF9C27B0,
      ),
    ]);
  }

  @override
  Future<void> close() async {}

  @override
  Future<int> insertCategory(Category category) async {
    final newCategory = category.copyWith(id: _nextCategoryId++);
    _categories.add(newCategory);
    return newCategory.id!;
  }

  @override
  Future<List<Category>> getCategories() async {
    return List.unmodifiable(_categories);
  }

  @override
  Future<List<Category>> getCategoriesByType(CategoryType type) async {
    return _categories.where((c) => c.type == type).toList();
  }

  @override
  Future<int> updateCategory(Category category) async {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteCategory(int id) async {
    final initialCount = _categories.length;
    _categories.removeWhere((c) => c.id == id);
    _records.removeWhere((r) => r.categoryId == id);
    return initialCount - _categories.length;
  }

  @override
  Future<int> insertRecord(Record record) async {
    final newRecord = record.copyWith(id: _nextRecordId++);
    _records.add(newRecord);
    return newRecord.id!;
  }

  @override
  Future<List<Record>> getRecords() async {
    _records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(_records);
  }

  @override
  Future<List<Record>> getRecordsByCategory(int categoryId) async {
    final filtered = _records.where((r) => r.categoryId == categoryId).toList();
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  @override
  Future<Record?> getRecordById(int id) async {
    try {
      return _records.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<int> updateRecord(Record record) async {
    final index = _records.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      _records[index] = record.copyWith(updatedAt: DateTime.now());
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteRecord(int id) async {
    final initialCount = _records.length;
    _records.removeWhere((r) => r.id == id);
    _reminders.removeWhere((r) => r.recordId == id);
    return initialCount - _records.length;
  }

  @override
  Future<int> insertReminder(Reminder reminder) async {
    final newReminder = reminder.copyWith(id: _nextReminderId++);
    _reminders.add(newReminder);
    return newReminder.id!;
  }

  @override
  Future<List<Reminder>> getReminders() async {
    _reminders.sort((a, b) => a.startTime.compareTo(b.startTime));
    return List.unmodifiable(_reminders);
  }

  @override
  Future<List<Reminder>> getActiveReminders() async {
    final active = _reminders.where((r) => r.isActive).toList();
    active.sort((a, b) => a.startTime.compareTo(b.startTime));
    return active;
  }

  @override
  Future<List<Reminder>> getRemindersByRecord(int recordId) async {
    final filtered = _reminders.where((r) => r.recordId == recordId).toList();
    filtered.sort((a, b) => a.startTime.compareTo(b.startTime));
    return filtered;
  }

  @override
  Future<int> updateReminder(Reminder reminder) async {
    final index = _reminders.indexWhere((r) => r.id == reminder.id);
    if (index != -1) {
      _reminders[index] = reminder;
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteReminder(int id) async {
    final initialCount = _reminders.length;
    _reminders.removeWhere((r) => r.id == id);
    return initialCount - _reminders.length;
  }
}

void main() {
  group('应用启动测试', () {
    testWidgets('应用正常启动并显示主界面', (WidgetTester tester) async {
      final mockStorage = MockStorageService();
      
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => ReminderProvider(storageService: mockStorage),
          child: const MyApp(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('周期提醒助手'), findsOneWidget);

      expect(find.text('植物'), findsOneWidget);
      expect(find.text('动物'), findsOneWidget);
      expect(find.text('人物'), findsOneWidget);

      expect(find.text('分类'), findsOneWidget);
      expect(find.text('提醒'), findsOneWidget);

      expect(find.byIcon(Icons.search), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);
    });

    testWidgets('空状态显示正确提示', (WidgetTester tester) async {
      final mockStorage = MockStorageService();
      
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => ReminderProvider(storageService: mockStorage),
          child: const MyApp(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('暂无记录'), findsOneWidget);
      expect(find.text('点击右下角 + 按钮添加记录'), findsOneWidget);
    });

    testWidgets('浮动按钮存在', (WidgetTester tester) async {
      final mockStorage = MockStorageService();
      
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => ReminderProvider(storageService: mockStorage),
          child: const MyApp(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('可以切换标签页', (WidgetTester tester) async {
      final mockStorage = MockStorageService();
      
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => ReminderProvider(storageService: mockStorage),
          child: const MyApp(),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('动物'));
      await tester.pumpAndSettle();
      expect(find.text('暂无记录'), findsOneWidget);

      await tester.tap(find.text('人物'));
      await tester.pumpAndSettle();
      expect(find.text('暂无记录'), findsOneWidget);

      await tester.tap(find.text('植物'));
      await tester.pumpAndSettle();
      expect(find.text('暂无记录'), findsOneWidget);
    });

    testWidgets('可以切换底部导航', (WidgetTester tester) async {
      final mockStorage = MockStorageService();
      
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => ReminderProvider(storageService: mockStorage),
          child: const MyApp(),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('提醒'));
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
    });

    testWidgets('搜索框可以输入文字', (WidgetTester tester) async {
      final mockStorage = MockStorageService();
      
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => ReminderProvider(storageService: mockStorage),
          child: const MyApp(),
        ),
      );

      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, '测试搜索');
      await tester.pump();

      expect(find.text('测试搜索'), findsOneWidget);
    });

    testWidgets('搜索后显示未找到提示', (WidgetTester tester) async {
      final mockStorage = MockStorageService();
      
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (context) => ReminderProvider(storageService: mockStorage),
          child: const MyApp(),
        ),
      );

      await tester.pumpAndSettle();

      final searchField = find.byType(TextField);
      await tester.enterText(searchField, '不存在的内容');
      await tester.pumpAndSettle();

      expect(find.text('未找到匹配的记录'), findsOneWidget);
    });
  });

  group('数据模型测试', () {
    test('CategoryType枚举显示名称正确', () {
      expect(CategoryType.plant.displayName, '植物');
      expect(CategoryType.animal.displayName, '动物');
      expect(CategoryType.person.displayName, '人物');
    });

    test('CategoryType默认图标正确', () {
      expect(CategoryType.plant.defaultIcon, '🌱');
      expect(CategoryType.animal.defaultIcon, '🐾');
      expect(CategoryType.person.defaultIcon, '👤');
    });

    test('Reminder重复周期文本正确', () {
      final now = DateTime.now();
      
      final daily = Reminder(
        recordId: 1,
        title: '测试',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 3,
        createdAt: now,
      );
      expect(daily.repeatText, '每3天');

      final weekly = Reminder(
        recordId: 1,
        title: '测试',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.weeks,
        repeatValue: 2,
        createdAt: now,
      );
      expect(weekly.repeatText, '每2周');

      final yearly = Reminder(
        recordId: 1,
        title: '测试',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.years,
        repeatValue: 1,
        createdAt: now,
      );
      expect(yearly.repeatText, '每1年');
    });

    test('Record格式化日期正确', () {
      final date = DateTime(2024, 4, 18, 14, 30);
      final record = Record(
        categoryId: 1,
        title: '测试',
        createdAt: date,
      );

      expect(record.formattedCreatedAt, '2024-04-18 14:30');
    });

    test('Category拷贝功能正常', () {
      final original = Category(
        id: 1,
        name: '原始名称',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      );

      final copied = original.copyWith(name: '新名称');

      expect(copied.id, original.id);
      expect(copied.name, '新名称');
      expect(copied.type, original.type);
      expect(copied.icon, original.icon);
      expect(copied.colorValue, original.colorValue);
    });

    test('Category序列化和反序列化', () {
      final original = Category(
        id: 1,
        name: '测试分类',
        type: CategoryType.animal,
        icon: '🐕',
        colorValue: 0xFFFF9800,
      );

      final map = original.toMap();
      final reconstructed = Category.fromMap(map);

      expect(reconstructed.id, original.id);
      expect(reconstructed.name, original.name);
      expect(reconstructed.type, original.type);
      expect(reconstructed.icon, original.icon);
      expect(reconstructed.colorValue, original.colorValue);
    });

    test('Record序列化和反序列化', () {
      final original = Record(
        id: 1,
        categoryId: 1,
        title: '测试记录',
        description: '这是一个测试描述',
        imagePath: '/test/image.jpg',
        createdAt: DateTime(2024, 4, 18, 14, 30),
        updatedAt: DateTime(2024, 4, 19, 10, 0),
      );

      final map = original.toMap();
      final reconstructed = Record.fromMap(map);

      expect(reconstructed.id, original.id);
      expect(reconstructed.categoryId, original.categoryId);
      expect(reconstructed.title, original.title);
      expect(reconstructed.description, original.description);
      expect(reconstructed.imagePath, original.imagePath);
      expect(reconstructed.createdAt.year, original.createdAt.year);
      expect(reconstructed.createdAt.month, original.createdAt.month);
      expect(reconstructed.createdAt.day, original.createdAt.day);
    });

    test('Reminder序列化和反序列化', () {
      final original = Reminder(
        id: 1,
        recordId: 1,
        title: '测试提醒',
        description: '这是一个测试提醒',
        startTime: DateTime(2024, 4, 20, 9, 0),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 7,
        isActive: true,
        lastTriggered: DateTime(2024, 4, 13, 9, 0),
        createdAt: DateTime(2024, 4, 1, 0, 0),
      );

      final map = original.toMap();
      final reconstructed = Reminder.fromMap(map);

      expect(reconstructed.id, original.id);
      expect(reconstructed.recordId, original.recordId);
      expect(reconstructed.title, original.title);
      expect(reconstructed.description, original.description);
      expect(reconstructed.isActive, original.isActive);
      expect(reconstructed.repeatInterval, original.repeatInterval);
      expect(reconstructed.repeatValue, original.repeatValue);
    });
  });

  group('搜索逻辑测试', () {
    test('搜索标题匹配', () {
      final records = [
        Record(
          id: 1,
          categoryId: 1,
          title: '我的绿萝',
          createdAt: DateTime.now(),
        ),
        Record(
          id: 2,
          categoryId: 1,
          title: '仙人掌',
          createdAt: DateTime.now(),
        ),
        Record(
          id: 3,
          categoryId: 2,
          title: '我的小狗',
          createdAt: DateTime.now(),
        ),
      ];

      final searchTerm = '绿';
      final filtered = records.where((record) {
        final titleLower = record.title.toLowerCase();
        final descLower = record.description?.toLowerCase() ?? '';
        final queryLower = searchTerm.toLowerCase();
        return titleLower.contains(queryLower) || descLower.contains(queryLower);
      }).toList();

      expect(filtered.length, 1);
      expect(filtered.first.title, '我的绿萝');
    });

    test('搜索描述匹配', () {
      final records = [
        Record(
          id: 1,
          categoryId: 1,
          title: '植物1',
          description: '需要每周浇水',
          createdAt: DateTime.now(),
        ),
        Record(
          id: 2,
          categoryId: 1,
          title: '植物2',
          description: '耐旱植物',
          createdAt: DateTime.now(),
        ),
      ];

      final searchTerm = '浇水';
      final filtered = records.where((record) {
        final titleLower = record.title.toLowerCase();
        final descLower = record.description?.toLowerCase() ?? '';
        final queryLower = searchTerm.toLowerCase();
        return titleLower.contains(queryLower) || descLower.contains(queryLower);
      }).toList();

      expect(filtered.length, 1);
      expect(filtered.first.title, '植物1');
    });

    test('搜索不区分大小写', () {
      final records = [
        Record(
          id: 1,
          categoryId: 1,
          title: 'My Plant',
          createdAt: DateTime.now(),
        ),
      ];

      final searchTerm = 'plant';
      final filtered = records.where((record) {
        final titleLower = record.title.toLowerCase();
        final descLower = record.description?.toLowerCase() ?? '';
        final queryLower = searchTerm.toLowerCase();
        return titleLower.contains(queryLower) || descLower.contains(queryLower);
      }).toList();

      expect(filtered.length, 1);
    });

    test('空搜索条件返回所有记录', () {
      final records = [
        Record(
          id: 1,
          categoryId: 1,
          title: '记录1',
          createdAt: DateTime.now(),
        ),
        Record(
          id: 2,
          categoryId: 1,
          title: '记录2',
          createdAt: DateTime.now(),
        ),
      ];

      final searchTerm = '';
      final filtered = searchTerm.isEmpty
          ? records
          : records.where((record) {
              final titleLower = record.title.toLowerCase();
              final descLower = record.description?.toLowerCase() ?? '';
              final queryLower = searchTerm.toLowerCase();
              return titleLower.contains(queryLower) || descLower.contains(queryLower);
            }).toList();

      expect(filtered.length, 2);
    });
  });

  group('提醒逻辑测试', () {
    test('获取下次提醒 - 未来时间', () {
      final now = DateTime.now();
      final futureTime = now.add(const Duration(days: 5));

      final reminders = [
        Reminder(
          id: 1,
          recordId: 1,
          title: '较远的提醒',
          startTime: now.add(const Duration(days: 10)),
          repeatInterval: ReminderRepeatInterval.days,
          repeatValue: 1,
          isActive: true,
          createdAt: now,
        ),
        Reminder(
          id: 2,
          recordId: 1,
          title: '较近的提醒',
          startTime: futureTime,
          repeatInterval: ReminderRepeatInterval.days,
          repeatValue: 1,
          isActive: true,
          createdAt: now,
        ),
      ];

      final activeReminders = reminders.where((r) => r.isActive).toList();
      activeReminders.sort((a, b) => a.startTime.compareTo(b.startTime));

      expect(activeReminders.first.title, '较近的提醒');
    });

    test('获取最近触发的提醒', () {
      final now = DateTime.now();

      final reminders = [
        Reminder(
          id: 1,
          recordId: 1,
          title: '旧提醒',
          startTime: now,
          repeatInterval: ReminderRepeatInterval.days,
          repeatValue: 1,
          lastTriggered: now.subtract(const Duration(days: 5)),
          createdAt: now,
        ),
        Reminder(
          id: 2,
          recordId: 1,
          title: '新提醒',
          startTime: now,
          repeatInterval: ReminderRepeatInterval.days,
          repeatValue: 1,
          lastTriggered: now.subtract(const Duration(days: 1)),
          createdAt: now,
        ),
        Reminder(
          id: 3,
          recordId: 1,
          title: '未触发',
          startTime: now,
          repeatInterval: ReminderRepeatInterval.days,
          repeatValue: 1,
          createdAt: now,
        ),
      ];

      final triggeredReminders = reminders.where((r) => r.lastTriggered != null).toList();
      expect(triggeredReminders.length, 2);

      triggeredReminders.sort((a, b) => b.lastTriggered!.compareTo(a.lastTriggered!));
      expect(triggeredReminders.first.title, '新提醒');
    });

    test('非活跃提醒不参与下次提醒计算', () {
      final now = DateTime.now();

      final reminders = [
        Reminder(
          id: 1,
          recordId: 1,
          title: '已禁用',
          startTime: now.add(const Duration(hours: 1)),
          repeatInterval: ReminderRepeatInterval.days,
          repeatValue: 1,
          isActive: false,
          createdAt: now,
        ),
        Reminder(
          id: 2,
          recordId: 1,
          title: '活跃提醒',
          startTime: now.add(const Duration(hours: 2)),
          repeatInterval: ReminderRepeatInterval.days,
          repeatValue: 1,
          isActive: true,
          createdAt: now,
        ),
      ];

      final activeReminders = reminders.where((r) => r.isActive).toList();
      expect(activeReminders.length, 1);
      expect(activeReminders.first.title, '活跃提醒');
    });

    test('重复周期时长计算正确', () {
      final now = DateTime.now();

      final daily = Reminder(
        recordId: 1,
        title: '每日',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        createdAt: now,
      );
      expect(daily.repeatDuration.inDays, 1);

      final weekly = Reminder(
        recordId: 1,
        title: '每周',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.weeks,
        repeatValue: 1,
        createdAt: now,
      );
      expect(weekly.repeatDuration.inDays, 7);

      final monthly = Reminder(
        recordId: 1,
        title: '每月',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.months,
        repeatValue: 1,
        createdAt: now,
      );
      expect(monthly.repeatDuration.inDays, 30);

      final yearly = Reminder(
        recordId: 1,
        title: '每年',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.years,
        repeatValue: 1,
        createdAt: now,
      );
      expect(yearly.repeatDuration.inDays, 365);
    });
  });
}
