import 'package:flutter_test/flutter_test.dart';
import 'package:lifecycle_reminder/models/category.dart';
import 'package:lifecycle_reminder/models/record.dart';
import 'package:lifecycle_reminder/models/reminder.dart';

void main() {
  group('数据模型测试', () {
    test('Category模型 - 创建和拷贝', () {
      final category = Category(
        id: 1,
        name: '绿植',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      );

      expect(category.id, 1);
      expect(category.name, '绿植');
      expect(category.type, CategoryType.plant);
      expect(category.icon, '🌿');
      expect(category.colorValue, 0xFF4CAF50);

      final copied = category.copyWith(name: '室内植物');
      expect(copied.id, 1);
      expect(copied.name, '室内植物');
      expect(copied.type, CategoryType.plant);
    });

    test('Category模型 - 序列化和反序列化', () {
      final category = Category(
        id: 1,
        name: '宠物',
        type: CategoryType.animal,
        icon: '🐕',
        colorValue: 0xFFFF9800,
      );

      final map = category.toMap();
      expect(map['id'], 1);
      expect(map['name'], '宠物');
      expect(map['type'], CategoryType.animal.index);

      final fromMap = Category.fromMap(map);
      expect(fromMap.id, category.id);
      expect(fromMap.name, category.name);
      expect(fromMap.type, category.type);
    });

    test('CategoryType枚举 - 显示名称', () {
      expect(CategoryType.plant.displayName, '植物');
      expect(CategoryType.animal.displayName, '动物');
      expect(CategoryType.person.displayName, '人物');
    });

    test('CategoryType枚举 - 默认图标', () {
      expect(CategoryType.plant.defaultIcon, '🌱');
      expect(CategoryType.animal.defaultIcon, '🐾');
      expect(CategoryType.person.defaultIcon, '👤');
    });

    test('Record模型 - 创建和拷贝', () {
      final now = DateTime.now();
      final record = Record(
        id: 1,
        categoryId: 1,
        title: '我的小绿萝',
        description: '需要每周浇水一次',
        imagePath: '/data/images/plant1.jpg',
        createdAt: now,
      );

      expect(record.id, 1);
      expect(record.title, '我的小绿萝');
      expect(record.categoryId, 1);
      expect(record.createdAt, now);

      final copied = record.copyWith(title: '更新后的绿萝');
      expect(copied.title, '更新后的绿萝');
      expect(copied.id, 1);
    });

    test('Record模型 - 格式化日期', () {
      final date = DateTime(2024, 4, 18, 14, 30);
      final record = Record(
        categoryId: 1,
        title: '测试',
        createdAt: date,
      );

      expect(record.formattedCreatedAt, '2024-04-18 14:30');
    });

    test('Reminder模型 - 创建和重复周期', () {
      final now = DateTime.now();
      final reminder = Reminder(
        id: 1,
        recordId: 1,
        title: '浇水',
        description: '记得给绿萝浇水',
        startTime: now.add(const Duration(days: 1)),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 7,
        createdAt: now,
      );

      expect(reminder.title, '浇水');
      expect(reminder.repeatInterval, ReminderRepeatInterval.days);
      expect(reminder.repeatValue, 7);
      expect(reminder.isActive, true);
    });

    test('Reminder模型 - 重复周期文本', () {
      final now = DateTime.now();
      
      final dailyReminder = Reminder(
        recordId: 1,
        title: '测试',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 3,
        createdAt: now,
      );
      expect(dailyReminder.repeatText, '每3天');

      final hourlyReminder = Reminder(
        recordId: 1,
        title: '测试',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.hours,
        repeatValue: 2,
        createdAt: now,
      );
      expect(hourlyReminder.repeatText, '每2小时');

      final weeklyReminder = Reminder(
        recordId: 1,
        title: '测试',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.weeks,
        repeatValue: 1,
        createdAt: now,
      );
      expect(weeklyReminder.repeatText, '每1周');
    });

    test('Reminder模型 - 重复周期时长', () {
      final now = DateTime.now();
      
      final dailyReminder = Reminder(
        recordId: 1,
        title: '测试',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 3,
        createdAt: now,
      );
      expect(dailyReminder.repeatDuration.inDays, 3);

      final hourlyReminder = Reminder(
        recordId: 1,
        title: '测试',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.hours,
        repeatValue: 2,
        createdAt: now,
      );
      expect(hourlyReminder.repeatDuration.inHours, 2);

      final weeklyReminder = Reminder(
        recordId: 1,
        title: '测试',
        startTime: now,
        repeatInterval: ReminderRepeatInterval.weeks,
        repeatValue: 2,
        createdAt: now,
      );
      expect(weeklyReminder.repeatDuration.inDays, 14);
    });

    test('ReminderRepeatInterval枚举 - 显示名称', () {
      expect(ReminderRepeatInterval.minutes.displayName, '分钟');
      expect(ReminderRepeatInterval.hours.displayName, '小时');
      expect(ReminderRepeatInterval.days.displayName, '天');
      expect(ReminderRepeatInterval.weeks.displayName, '周');
      expect(ReminderRepeatInterval.months.displayName, '月');
      expect(ReminderRepeatInterval.years.displayName, '年');
    });
  });

  group('数据序列化测试', () {
    test('Category完整序列化流程', () {
      final original = Category(
        id: 5,
        name: '家人健康',
        type: CategoryType.person,
        icon: '🏥',
        colorValue: 0xFFE91E63,
      );

      final map = original.toMap();
      final reconstructed = Category.fromMap(map);

      expect(reconstructed.id, original.id);
      expect(reconstructed.name, original.name);
      expect(reconstructed.type, original.type);
      expect(reconstructed.icon, original.icon);
      expect(reconstructed.colorValue, original.colorValue);
    });

    test('Record完整序列化流程', () {
      final original = Record(
        id: 10,
        categoryId: 3,
        title: '妈妈的生日记录',
        description: '每年6月15日生日，提前准备礼物',
        imagePath: '/storage/emulated/0/DCIM/mom.jpg',
        createdAt: DateTime(2024, 1, 1, 10, 0, 0),
        updatedAt: DateTime(2024, 3, 15, 16, 30, 0),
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
      expect(reconstructed.updatedAt?.day, original.updatedAt?.day);
    });

    test('Reminder完整序列化流程', () {
      final original = Reminder(
        id: 100,
        recordId: 50,
        title: '吃药提醒',
        description: '每天饭后吃降压药',
        startTime: DateTime(2024, 4, 18, 8, 0, 0),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        isActive: true,
        lastTriggered: DateTime(2024, 4, 17, 8, 0, 0),
        createdAt: DateTime(2024, 4, 1, 0, 0, 0),
      );

      final map = original.toMap();
      expect(map['id'], 100);
      expect(map['recordId'], 50);
      expect(map['title'], '吃药提醒');
      expect(map['isActive'], 1);

      final reconstructed = Reminder.fromMap(map);
      expect(reconstructed.id, original.id);
      expect(reconstructed.recordId, original.recordId);
      expect(reconstructed.title, original.title);
      expect(reconstructed.isActive, original.isActive);
      expect(reconstructed.repeatInterval, original.repeatInterval);
      expect(reconstructed.repeatValue, original.repeatValue);
    });

    test('Reminder无关联记录时的序列化', () {
      final original = Reminder(
        id: 1,
        title: '独立提醒',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.weeks,
        repeatValue: 2,
        createdAt: DateTime.now(),
      );

      final map = original.toMap();
      expect(map['recordId'], isNull);

      final reconstructed = Reminder.fromMap(map);
      expect(reconstructed.recordId, isNull);
    });
  });

  group('边界条件测试', () {
    test('Record空描述处理', () {
      final record = Record(
        id: 1,
        categoryId: 1,
        title: '只有标题',
        createdAt: DateTime.now(),
      );

      expect(record.description, isNull);
      expect(record.imagePath, isNull);
      expect(record.updatedAt, isNull);
    });

    test('Category空图标处理', () {
      final category = Category(
        name: '测试分类',
        type: CategoryType.plant,
        colorValue: 0xFF000000,
      );

      expect(category.icon, isNull);
      expect(category.id, isNull);
    });

    test('Reminder禁用状态', () {
      final reminder = Reminder(
        id: 1,
        recordId: 1,
        title: '已禁用',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 1,
        isActive: false,
        createdAt: DateTime.now(),
      );

      expect(reminder.isActive, false);
      final map = reminder.toMap();
      expect(map['isActive'], 0);
    });

    test('最大重复值测试', () {
      final reminder = Reminder(
        id: 1,
        recordId: 1,
        title: '大周期',
        startTime: DateTime.now(),
        repeatInterval: ReminderRepeatInterval.years,
        repeatValue: 100,
        createdAt: DateTime.now(),
      );

      expect(reminder.repeatValue, 100);
      expect(reminder.repeatText, '每100年');
    });
  });
}
