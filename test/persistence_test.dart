import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifecycle_reminder/models/category.dart';
import 'package:lifecycle_reminder/models/entry.dart';
import 'package:lifecycle_reminder/models/reminder.dart';
import 'package:lifecycle_reminder/models/user.dart';
import 'package:lifecycle_reminder/services/web_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel('plugins.flutter.io/shared_preferences')
      .setMockMethodCallHandler(null);

  group('WebStorageService 持久化测试', () {
    setUp(() async {
      WebStorageService.reset();
      SharedPreferences.setMockInitialValues({});
    });

    tearDown(() {
      WebStorageService.reset();
    });

    test('1. 用户注册后数据应正确保存', () async {
      final storage = WebStorageService();
      await storage.init();

      final testUser = User(
        username: 'qq01',
        passwordHash: 'hash_123456',
        createdAt: DateTime.now(),
      );

      final userId = await storage.insertUser(testUser);
      expect(userId, greaterThan(0));

      final foundUser = await storage.getUserByUsername('qq01');
      expect(foundUser, isNotNull);
      expect(foundUser!.username, 'qq01');
      expect(foundUser.id, userId);
    });

    test('2. 模拟重启应用后用户数据应保留', () async {
      final storage1 = WebStorageService();
      await storage1.init();

      final testUser = User(
        username: 'qq01',
        passwordHash: 'hash_123456',
        createdAt: DateTime.now(),
      );

      final userId = await storage1.insertUser(testUser);
      expect(userId, greaterThan(0));

      final savedUser = await storage1.getUserById(userId);
      expect(savedUser, isNotNull);
      expect(savedUser!.username, 'qq01');

      WebStorageService.reset();

      final storage2 = WebStorageService();
      await storage2.init();

      final foundUser = await storage2.getUserByUsername('qq01');
      expect(
        foundUser,
        isNotNull,
        reason: '重启应用后用户数据应该存在。'
                ' 用户名 qq01 应该能被找到。',
      );
      expect(foundUser!.id, userId);
      expect(foundUser.username, 'qq01');
    });

    test('3. 添加分类后数据应保留', () async {
      final storage1 = WebStorageService();
      await storage1.init();

      final testUser = User(
        username: 'test_user',
        passwordHash: 'hash_test',
        createdAt: DateTime.now(),
      );
      final userId = await storage1.insertUser(testUser);

      final category = Category(
        userId: userId,
        name: '绿植',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      );
      final categoryId = await storage1.insertCategory(category);
      expect(categoryId, greaterThan(0));

      WebStorageService.reset();

      final storage2 = WebStorageService();
      await storage2.init();

      final categories = await storage2.getCategoriesByUser(userId);
      expect(
        categories.length,
        greaterThan(0),
        reason: '重启应用后分类数据应该存在。',
      );
      expect(categories.first.name, '绿植');
      expect(categories.first.id, categoryId);
    });

    test('4. 添加记录后数据应保留', () async {
      final storage1 = WebStorageService();
      await storage1.init();

      final testUser = User(
        username: 'test_user2',
        passwordHash: 'hash_test2',
        createdAt: DateTime.now(),
      );
      final userId = await storage1.insertUser(testUser);

      final category = Category(
        userId: userId,
        name: '绿植',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      );
      final categoryId = await storage1.insertCategory(category);

      final entry = Entry(
        userId: userId,
        categoryId: categoryId,
        title: '我的绿萝',
        description: '需要每周浇水',
        createdAt: DateTime.now(),
      );
      final entryId = await storage1.insertRecord(entry);
      expect(entryId, greaterThan(0));

      WebStorageService.reset();

      final storage2 = WebStorageService();
      await storage2.init();

      final records = await storage2.getRecordsByUser(userId);
      expect(
        records.length,
        greaterThan(0),
        reason: '重启应用后记录数据应该存在。',
      );
      expect(records.first.title, '我的绿萝');
      expect(records.first.id, entryId);
    });

    test('5. 添加提醒后数据应保留', () async {
      final storage1 = WebStorageService();
      await storage1.init();

      final testUser = User(
        username: 'test_user3',
        passwordHash: 'hash_test3',
        createdAt: DateTime.now(),
      );
      final userId = await storage1.insertUser(testUser);

      final category = Category(
        userId: userId,
        name: '绿植',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      );
      final categoryId = await storage1.insertCategory(category);

      final entry = Entry(
        userId: userId,
        categoryId: categoryId,
        title: '我的绿萝',
        createdAt: DateTime.now(),
      );
      final entryId = await storage1.insertRecord(entry);

      final reminder = Reminder(
        userId: userId,
        recordId: entryId,
        categoryId: categoryId,
        title: '浇水提醒',
        description: '记得给绿萝浇水',
        startTime: DateTime.now().add(const Duration(days: 1)),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 7,
        isActive: true,
        createdAt: DateTime.now(),
      );
      final reminderId = await storage1.insertReminder(reminder);
      expect(reminderId, greaterThan(0));

      WebStorageService.reset();

      final storage2 = WebStorageService();
      await storage2.init();

      final reminders = await storage2.getRemindersByUser(userId);
      expect(
        reminders.length,
        greaterThan(0),
        reason: '重启应用后提醒数据应该存在。',
      );
      expect(reminders.first.title, '浇水提醒');
      expect(reminders.first.id, reminderId);
    });

    test('6. 完整流程测试：注册->添加数据->重启->验证', () async {
      final storage1 = WebStorageService();
      await storage1.init();

      final user = User(
        username: 'qq01',
        passwordHash: 'hash_MTIzNDU2',
        createdAt: DateTime.now(),
      );
      final userId = await storage1.insertUser(user);

      final category = Category(
        userId: userId,
        name: '绿植',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      );
      final categoryId = await storage1.insertCategory(category);

      final entry = Entry(
        userId: userId,
        categoryId: categoryId,
        title: '我的绿萝',
        description: '每周浇水一次',
        createdAt: DateTime.now(),
      );
      final entryId = await storage1.insertRecord(entry);

      final reminder = Reminder(
        userId: userId,
        recordId: entryId,
        categoryId: categoryId,
        title: '浇水提醒',
        startTime: DateTime.now().add(const Duration(days: 1)),
        repeatInterval: ReminderRepeatInterval.days,
        repeatValue: 7,
        createdAt: DateTime.now(),
      );
      await storage1.insertReminder(reminder);

      WebStorageService.reset();

      final storage2 = WebStorageService();
      await storage2.init();

      final foundUser = await storage2.getUserByUsername('qq01');
      expect(
        foundUser,
        isNotNull,
        reason: '关键验证：重启后用户 qq01 应该存在！'
                ' 如果此测试失败，说明持久化有问题。',
      );
      expect(foundUser!.id, userId);

      final categories = await storage2.getCategoriesByUser(userId);
      expect(categories.length, greaterThan(0));
      expect(categories.first.name, '绿植');

      final records = await storage2.getRecordsByUser(userId);
      expect(records.length, greaterThan(0));
      expect(records.first.title, '我的绿萝');

      final reminders = await storage2.getRemindersByUser(userId);
      expect(reminders.length, greaterThan(0));
      expect(reminders.first.title, '浇水提醒');
    });

    test('7. 空存储初始化不应该删除现有数据', () async {
      SharedPreferences.setMockInitialValues({
        'users': [
          jsonEncode(User(
            id: 1,
            username: 'existing_user',
            passwordHash: 'hash_existing',
            createdAt: DateTime.now(),
          ).toMap())
        ],
      });

      final storage = WebStorageService();
      await storage.init();

      final foundUser = await storage.getUserByUsername('existing_user');
      expect(
        foundUser,
        isNotNull,
        reason: '初始化时不应该删除已存在的用户数据。',
      );
      expect(foundUser!.username, 'existing_user');
    });
  });
}
