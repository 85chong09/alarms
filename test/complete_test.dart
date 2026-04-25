import 'package:flutter_test/flutter_test.dart';
import 'package:lifecycle_reminder/models/category.dart';
import 'package:lifecycle_reminder/models/record.dart';
import 'package:lifecycle_reminder/models/reminder.dart';
import 'package:lifecycle_reminder/services/web_storage_service.dart';

void main() {
  group('搜索功能测试', () {
    test('Record搜索 - 标题匹配', () {
      final record = Record(
        id: 1,
        categoryId: 1,
        title: '我的小绿萝',
        description: '需要每周浇水',
        createdAt: DateTime.now(),
      );

      expect(record.title.toLowerCase().contains('绿萝'), isTrue);
      expect(record.title.toLowerCase().contains('仙人掌'), isFalse);
    });

    test('Record搜索 - 描述匹配', () {
      final record = Record(
        id: 1,
        categoryId: 1,
        title: '测试',
        description: '这是一个重要的提醒记录',
        createdAt: DateTime.now(),
      );

      expect(record.description?.toLowerCase().contains('重要') ?? false, isTrue);
      expect(record.description?.toLowerCase().contains('无关') ?? false, isFalse);
    });

    test('Record搜索 - 空描述不匹配', () {
      final record = Record(
        id: 1,
        categoryId: 1,
        title: '测试',
        createdAt: DateTime.now(),
      );

      expect(record.description?.toLowerCase().contains('测试') ?? false, isFalse);
    });

    test('搜索过滤逻辑 - 按类型过滤记录', () {
      final plantCategory = Category(
        id: 1,
        name: '绿植',
        type: CategoryType.plant,
        colorValue: 0xFF4CAF50,
      );

      final animalCategory = Category(
        id: 2,
        name: '宠物',
        type: CategoryType.animal,
        colorValue: 0xFFFF9800,
      );

      final plantRecord = Record(
        id: 1,
        categoryId: 1,
        title: '绿萝',
        createdAt: DateTime.now(),
      );

      final animalRecord = Record(
        id: 2,
        categoryId: 2,
        title: '小狗',
        createdAt: DateTime.now(),
      );

      final records = [plantRecord, animalRecord];

      final plantRecords = records.where((r) => r.categoryId == plantCategory.id).toList();
      expect(plantRecords.length, 1);
      expect(plantRecords.first.title, '绿萝');

      final animalRecords = records.where((r) => r.categoryId == animalCategory.id).toList();
      expect(animalRecords.length, 1);
      expect(animalRecords.first.title, '小狗');
    });
  });

  group('提醒逻辑测试', () {
    test('下次提醒时间计算 - 未来时间', () {
      final now = DateTime.now();
      final futureTime = now.add(const Duration(days: 5));

      final reminder = Reminder(
        id: 1,
        recordId: 1,
        title: '浇水',
        startTime: futureTime,
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 7,
        createdAt: now,
      );

      expect(reminder.startTime.isAfter(now), isTrue);
    });

    test('下次提醒时间计算 - 过去时间需要迭代', () {
      final now = DateTime.now();
      final pastTime = now.subtract(const Duration(days: 10));

      final reminder = Reminder(
        id: 1,
        recordId: 1,
        title: '浇水',
        startTime: pastTime,
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 7,
        createdAt: now,
      );

      DateTime nextTrigger = reminder.startTime;
      while (nextTrigger.isBefore(now)) {
        nextTrigger = nextTrigger.add(reminder.repeatDuration);
      }

      expect(nextTrigger.isAfter(now), isTrue);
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

    test('获取下一个提醒 - 多个活跃提醒', () {
      final now = DateTime.now();

      final reminder1 = Reminder(
        id: 1,
        recordId: 1,
        title: '较远的提醒',
        startTime: now.add(const Duration(days: 5)),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        isActive: true,
        createdAt: now,
      );

      final reminder2 = Reminder(
        id: 2,
        recordId: 1,
        title: '较近的提醒',
        startTime: now.add(const Duration(days: 2)),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        isActive: true,
        createdAt: now,
      );

      final reminder3 = Reminder(
        id: 3,
        recordId: 1,
        title: '已禁用',
        startTime: now.add(const Duration(days: 1)),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        isActive: false,
        createdAt: now,
      );

      final activeReminders = [reminder1, reminder2, reminder3]
          .where((r) => r.isActive)
          .toList();

      expect(activeReminders.length, 2);

      activeReminders.sort((a, b) => a.startTime.compareTo(b.startTime));
      expect(activeReminders.first.title, '较近的提醒');
    });

    test('提醒重复周期计算 - 各种间隔', () {
      final now = DateTime.now();

      final dailyReminder = Reminder(
        id: 1,
        recordId: 1,
        title: '每日',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        createdAt: now,
      );
      expect(dailyReminder.repeatDuration.inDays, 1);

      final weeklyReminder = Reminder(
        id: 2,
        recordId: 1,
        title: '每周',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.weeks,
        repeatValue: 2,
        createdAt: now,
      );
      expect(weeklyReminder.repeatDuration.inDays, 14);

      final monthlyReminder = Reminder(
        id: 3,
        recordId: 1,
        title: '每月',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.months,
        repeatValue: 1,
        createdAt: now,
      );
      expect(monthlyReminder.repeatDuration.inDays, 30);

      final yearlyReminder = Reminder(
        id: 4,
        recordId: 1,
        title: '每年',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.years,
        repeatValue: 1,
        createdAt: now,
      );
      expect(yearlyReminder.repeatDuration.inDays, 365);
    });
  });

  group('Web存储服务测试', () {
    late WebStorageService storageService;

    setUp(() {
      storageService = WebStorageService();
    });

    test('WebStorageService初始化 - 应该创建默认分类', () async {
      await storageService.init();
      
      final categories = await storageService.getCategories();
      expect(categories.length, 5);
      
      final plantCategories = await storageService.getCategoriesByType(CategoryType.plant);
      expect(plantCategories.length, 2);
      
      final animalCategories = await storageService.getCategoriesByType(CategoryType.animal);
      expect(animalCategories.length, 1);
      
      final personCategories = await storageService.getCategoriesByType(CategoryType.person);
      expect(personCategories.length, 2);
    });

    test('WebStorageService - 插入和获取记录', () async {
      await storageService.init();
      
      final categories = await storageService.getCategories();
      final category = categories.first;

      final record = Record(
        categoryId: category.id!,
        title: '测试记录',
        description: '这是一条测试记录',
        createdAt: DateTime.now(),
      );

      final id = await storageService.insertRecord(record);
      expect(id, greaterThan(0));

      final records = await storageService.getRecords();
      expect(records.length, 1);
      expect(records.first.title, '测试记录');
    });

    test('WebStorageService - 更新记录', () async {
      await storageService.init();
      
      final categories = await storageService.getCategories();
      final category = categories.first;

      final record = Record(
        categoryId: category.id!,
        title: '原始标题',
        createdAt: DateTime.now(),
      );

      final id = await storageService.insertRecord(record);
      
      final updatedRecord = Record(
        id: id,
        categoryId: category.id!,
        title: '更新后的标题',
        createdAt: record.createdAt,
      );

      final result = await storageService.updateRecord(updatedRecord);
      expect(result, 1);

      final records = await storageService.getRecords();
      expect(records.first.title, '更新后的标题');
    });

    test('WebStorageService - 删除记录', () async {
      await storageService.init();
      
      final categories = await storageService.getCategories();
      final category = categories.first;

      final record = Record(
        categoryId: category.id!,
        title: '要删除的记录',
        createdAt: DateTime.now(),
      );

      final id = await storageService.insertRecord(record);
      
      var records = await storageService.getRecords();
      expect(records.length, 1);

      final result = await storageService.deleteRecord(id);
      expect(result, 1);

      records = await storageService.getRecords();
      expect(records.length, 0);
    });

    test('WebStorageService - 插入和获取提醒', () async {
      await storageService.init();
      
      final categories = await storageService.getCategories();
      final category = categories.first;

      final record = Record(
        categoryId: category.id!,
        title: '测试记录',
        createdAt: DateTime.now(),
      );

      final recordId = await storageService.insertRecord(record);

      final reminder = Reminder(
        recordId: recordId,
        title: '测试提醒',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        createdAt: DateTime.now(),
      );

      final id = await storageService.insertReminder(reminder);
      expect(id, greaterThan(0));

      final reminders = await storageService.getReminders();
      expect(reminders.length, 1);
      expect(reminders.first.title, '测试提醒');
    });

    test('WebStorageService - 活跃提醒过滤', () async {
      await storageService.init();
      
      final categories = await storageService.getCategories();
      final category = categories.first;

      final record = Record(
        categoryId: category.id!,
        title: '测试记录',
        createdAt: DateTime.now(),
      );

      final recordId = await storageService.insertRecord(record);

      final activeReminder = Reminder(
        recordId: recordId,
        title: '活跃提醒',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        isActive: true,
        createdAt: DateTime.now(),
      );

      final inactiveReminder = Reminder(
        recordId: recordId,
        title: '非活跃提醒',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        isActive: false,
        createdAt: DateTime.now(),
      );

      await storageService.insertReminder(activeReminder);
      await storageService.insertReminder(inactiveReminder);

      final activeReminders = await storageService.getActiveReminders();
      expect(activeReminders.length, 1);
      expect(activeReminders.first.title, '活跃提醒');
    });

    test('WebStorageService - 按记录获取提醒', () async {
      await storageService.init();
      
      final categories = await storageService.getCategories();
      final category = categories.first;

      final record1 = Record(
        categoryId: category.id!,
        title: '记录1',
        createdAt: DateTime.now(),
      );

      final record2 = Record(
        categoryId: category.id!,
        title: '记录2',
        createdAt: DateTime.now(),
      );

      final recordId1 = await storageService.insertRecord(record1);
      final recordId2 = await storageService.insertRecord(record2);

      final reminder1 = Reminder(
        recordId: recordId1,
        title: '记录1的提醒',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        createdAt: DateTime.now(),
      );

      final reminder2 = Reminder(
        recordId: recordId2,
        title: '记录2的提醒',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        createdAt: DateTime.now(),
      );

      await storageService.insertReminder(reminder1);
      await storageService.insertReminder(reminder2);

      final reminders1 = await storageService.getRemindersByRecord(recordId1);
      expect(reminders1.length, 1);
      expect(reminders1.first.title, '记录1的提醒');

      final reminders2 = await storageService.getRemindersByRecord(recordId2);
      expect(reminders2.length, 1);
      expect(reminders2.first.title, '记录2的提醒');
    });
  });

  group('分类管理测试', () {
    test('CategoryType枚举 - 所有类型', () {
      expect(CategoryType.values.length, 3);
      expect(CategoryType.plant.index, 0);
      expect(CategoryType.animal.index, 1);
      expect(CategoryType.person.index, 2);
    });

    test('CategoryType显示名称 - 中文本地化', () {
      expect(CategoryType.plant.displayName, '植物');
      expect(CategoryType.animal.displayName, '动物');
      expect(CategoryType.person.displayName, '人物');
    });

    test('CategoryType默认图标', () {
      expect(CategoryType.plant.defaultIcon, '🌱');
      expect(CategoryType.animal.defaultIcon, '🐾');
      expect(CategoryType.person.defaultIcon, '👤');
    });

    test('Category拷贝 - 只修改指定字段', () {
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

    test('Category拷贝 - 修改类型', () {
      final original = Category(
        id: 1,
        name: '测试',
        type: CategoryType.plant,
        colorValue: 0xFF4CAF50,
      );

      final copied = original.copyWith(type: CategoryType.animal);

      expect(copied.type, CategoryType.animal);
      expect(copied.name, original.name);
    });
  });

  group('日期格式化测试', () {
    test('Record日期格式化', () {
      final date = DateTime(2024, 4, 18, 14, 30, 0);
      final record = Record(
        categoryId: 1,
        title: '测试',
        createdAt: date,
      );

      expect(record.formattedCreatedAt, '2024-04-18 14:30');
    });

    test('Record更新日期格式化 - 有值', () {
      final createdAt = DateTime(2024, 4, 1, 10, 0, 0);
      final updatedAt = DateTime(2024, 4, 18, 14, 30, 0);
      final record = Record(
        categoryId: 1,
        title: '测试',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      expect(record.formattedUpdatedAt, '2024-04-18 14:30');
    });

    test('Record更新日期格式化 - 无值', () {
      final record = Record(
        categoryId: 1,
        title: '测试',
        createdAt: DateTime.now(),
      );

      expect(record.formattedUpdatedAt, '');
    });

    test('Reminder开始时间格式化', () {
      final startTime = DateTime(2024, 5, 1, 9, 0, 0);
      final reminder = Reminder(
        recordId: 1,
        title: '测试',
        startTime: startTime,
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        createdAt: DateTime.now(),
      );

      expect(reminder.formattedStartTime, '2024-05-01 09:00');
    });
  });

  group('边界条件测试', () {
    test('Record - 最大长度标题', () {
      final longTitle = '这是一个非常长的标题，用于测试边界条件，看看系统是否能够正常处理长字符串。' * 10;
      
      final record = Record(
        categoryId: 1,
        title: longTitle,
        createdAt: DateTime.now(),
      );

      expect(record.title, longTitle);
      expect(record.title.length, greaterThan(100));
    });

    test('Reminder - 零重复值', () {
      final reminder = Reminder(
        recordId: 1,
        title: '测试',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 0,
        createdAt: DateTime.now(),
      );

      expect(reminder.repeatValue, 0);
      expect(reminder.repeatDuration.inDays, 0);
    });

    test('Category - 颜色边界值', () {
      final category = Category(
        name: '测试',
        type: CategoryType.plant,
        colorValue: 0x00000000,
      );

      expect(category.colorValue, 0x00000000);

      final category2 = Category(
        name: '测试2',
        type: CategoryType.plant,
        colorValue: 0xFFFFFFFF,
      );

      expect(category2.colorValue, 0xFFFFFFFF);
    });

    test('Reminder - 最大日期值', () {
      final maxDate = DateTime(9999, 12, 31, 23, 59, 59);
      final reminder = Reminder(
        recordId: 1,
        title: '未来提醒',
        startTime: maxDate,
        repeatInterval: ReminderRepeatInterval.years,
        repeatValue: 1,
        createdAt: DateTime.now(),
      );

      expect(reminder.startTime.year, 9999);
    });

    test('Reminder - 最小日期值', () {
      final minDate = DateTime(1, 1, 1, 0, 0, 0);
      final reminder = Reminder(
        recordId: 1,
        title: '过去提醒',
        startTime: minDate,
        repeatInterval: ReminderRepeatInterval.years,
        repeatValue: 1,
        createdAt: DateTime.now(),
      );

      expect(reminder.startTime.year, 1);
    });
  });

  group('集成测试 - 数据流程', () {
    test('完整数据流程 - 创建分类->添加记录->设置提醒', () async {
      final storage = WebStorageService();
      await storage.init();

      final originalCategories = await storage.getCategories();
      expect(originalCategories.length, 5);

      final plantCategories = await storage.getCategoriesByType(CategoryType.plant);
      expect(plantCategories.isNotEmpty, isTrue);

      final category = plantCategories.first;

      final record = Record(
        categoryId: category.id!,
        title: '我的绿萝',
        description: '需要每周浇水一次',
        createdAt: DateTime.now(),
      );

      final recordId = await storage.insertRecord(record);
      expect(recordId, greaterThan(0));

      final records = await storage.getRecordsByCategory(category.id!);
      expect(records.length, 1);
      expect(records.first.title, '我的绿萝');

      final now = DateTime.now();
      final reminder = Reminder(
        recordId: recordId,
        title: '浇水提醒',
        description: '记得给绿萝浇水',
        startTime: now.add(const Duration(days: 1)),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 7,
        isActive: true,
        createdAt: now,
      );

      final reminderId = await storage.insertReminder(reminder);
      expect(reminderId, greaterThan(0));

      final recordReminders = await storage.getRemindersByRecord(recordId);
      expect(recordReminders.length, 1);
      expect(recordReminders.first.title, '浇水提醒');
      expect(recordReminders.first.isActive, isTrue);

      final activeReminders = await storage.getActiveReminders();
      expect(activeReminders.length, 1);
    });

    test('级联删除 - 删除分类时删除关联记录和提醒', () async {
      final storage = WebStorageService();
      await storage.init();

      final category = Category(
        name: '临时分类',
        type: CategoryType.plant,
        colorValue: 0xFF4CAF50,
      );

      final categoryId = await storage.insertCategory(category);

      final record = Record(
        categoryId: categoryId,
        title: '临时记录',
        createdAt: DateTime.now(),
      );

      final recordId = await storage.insertRecord(record);

      final reminder = Reminder(
        recordId: recordId,
        title: '临时提醒',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        createdAt: DateTime.now(),
      );

      await storage.insertReminder(reminder);

      var records = await storage.getRecordsByCategory(categoryId);
      expect(records.length, 1);

      var reminders = await storage.getRemindersByRecord(recordId);
      expect(reminders.length, 1);

      await storage.deleteCategory(categoryId);

      records = await storage.getRecordsByCategory(categoryId);
      expect(records.length, 0);

      reminders = await storage.getRemindersByRecord(recordId);
      expect(reminders.length, 0);
    });

    test('搜索功能集成 - 按关键词过滤记录', () {
      final records = [
        Record(
          id: 1,
          categoryId: 1,
          title: '我的绿萝',
          description: '需要每周浇水',
          createdAt: DateTime.now(),
        ),
        Record(
          id: 2,
          categoryId: 1,
          title: '仙人掌',
          description: '耐旱植物',
          createdAt: DateTime.now(),
        ),
        Record(
          id: 3,
          categoryId: 2,
          title: '我的小狗',
          description: '每天需要遛弯',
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

      final searchTerm2 = '每';
      final filtered2 = records.where((record) {
        final titleLower = record.title.toLowerCase();
        final descLower = record.description?.toLowerCase() ?? '';
        final queryLower = searchTerm2.toLowerCase();
        return titleLower.contains(queryLower) || descLower.contains(queryLower);
      }).toList();

      expect(filtered2.length, 2);
    });
  });
}
