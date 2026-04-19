import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import '../models/record.dart';
import '../models/reminder.dart';
import 'storage_service.dart';

class WebStorageService implements StorageService {
  static const String _categoriesKey = 'categories';
  static const String _recordsKey = 'records';
  static const String _remindersKey = 'reminders';
  static const String _initializedKey = 'initialized';

  SharedPreferences? _prefs;
  int _nextCategoryId = 1;
  int _nextRecordId = 1;
  int _nextReminderId = 1;

  @override
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    final isInitialized = _prefs!.getBool(_initializedKey) ?? false;
    if (!isInitialized) {
      await _initializeDefaultData();
      await _prefs!.setBool(_initializedKey, true);
    } else {
      _updateNextIds();
    }
  }

  Future<void> _initializeDefaultData() async {
    final defaultCategories = [
      Category(
        id: 1,
        name: '绿植',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      ),
      Category(
        id: 2,
        name: '花卉',
        type: CategoryType.plant,
        icon: '🌸',
        colorValue: 0xFFE91E63,
      ),
      Category(
        id: 3,
        name: '宠物',
        type: CategoryType.animal,
        icon: '🐕',
        colorValue: 0xFFFF9800,
      ),
      Category(
        id: 4,
        name: '家人',
        type: CategoryType.person,
        icon: '👨‍👩‍👧',
        colorValue: 0xFF2196F3,
      ),
      Category(
        id: 5,
        name: '自己',
        type: CategoryType.person,
        icon: '🧑',
        colorValue: 0xFF9C27B0,
      ),
    ];

    _nextCategoryId = 6;

    final categoriesJson = defaultCategories.map((c) => c.toMap()).toList();
    await _prefs!.setStringList(
      _categoriesKey,
      categoriesJson.map((m) => json.encode(m)).toList(),
    );

    await _prefs!.setStringList(_recordsKey, []);
    await _prefs!.setStringList(_remindersKey, []);
  }

  void _updateNextIds() {
    final categories = _getCategoriesFromPrefs();
    if (categories.isNotEmpty) {
      _nextCategoryId = categories.map((c) => c.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    }

    final records = _getRecordsFromPrefs();
    if (records.isNotEmpty) {
      _nextRecordId = records.map((r) => r.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    }

    final reminders = _getRemindersFromPrefs();
    if (reminders.isNotEmpty) {
      _nextReminderId = reminders.map((r) => r.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    }
  }

  List<Category> _getCategoriesFromPrefs() {
    final jsonStrings = _prefs!.getStringList(_categoriesKey) ?? [];
    return jsonStrings.map((s) {
      final map = json.decode(s) as Map<String, dynamic>;
      return Category.fromMap(map);
    }).toList();
  }

  Future<void> _saveCategoriesToPrefs(List<Category> categories) async {
    final jsonStrings = categories.map((c) => json.encode(c.toMap())).toList();
    await _prefs!.setStringList(_categoriesKey, jsonStrings);
  }

  List<Record> _getRecordsFromPrefs() {
    final jsonStrings = _prefs!.getStringList(_recordsKey) ?? [];
    return jsonStrings.map((s) {
      final map = json.decode(s) as Map<String, dynamic>;
      return Record.fromMap(map);
    }).toList();
  }

  Future<void> _saveRecordsToPrefs(List<Record> records) async {
    final jsonStrings = records.map((r) => json.encode(r.toMap())).toList();
    await _prefs!.setStringList(_recordsKey, jsonStrings);
  }

  List<Reminder> _getRemindersFromPrefs() {
    final jsonStrings = _prefs!.getStringList(_remindersKey) ?? [];
    return jsonStrings.map((s) {
      final map = json.decode(s) as Map<String, dynamic>;
      return Reminder.fromMap(map);
    }).toList();
  }

  Future<void> _saveRemindersToPrefs(List<Reminder> reminders) async {
    final jsonStrings = reminders.map((r) => json.encode(r.toMap())).toList();
    await _prefs!.setStringList(_remindersKey, jsonStrings);
  }

  @override
  Future<void> close() async {}

  @override
  Future<int> insertCategory(Category category) async {
    final categories = _getCategoriesFromPrefs();
    final newCategory = category.copyWith(id: _nextCategoryId++);
    categories.add(newCategory);
    await _saveCategoriesToPrefs(categories);
    return newCategory.id!;
  }

  @override
  Future<List<Category>> getCategories() async {
    return _getCategoriesFromPrefs();
  }

  @override
  Future<List<Category>> getCategoriesByType(CategoryType type) async {
    final categories = _getCategoriesFromPrefs();
    return categories.where((c) => c.type == type).toList();
  }

  @override
  Future<int> updateCategory(Category category) async {
    final categories = _getCategoriesFromPrefs();
    final index = categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      categories[index] = category;
      await _saveCategoriesToPrefs(categories);
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteCategory(int id) async {
    final categories = _getCategoriesFromPrefs();
    final initialCount = categories.length;
    categories.removeWhere((c) => c.id == id);
    await _saveCategoriesToPrefs(categories);
    
    final records = _getRecordsFromPrefs();
    final recordsToDelete = records.where((r) => r.categoryId == id).map((r) => r.id).toList();
    records.removeWhere((r) => r.categoryId == id);
    await _saveRecordsToPrefs(records);
    
    final reminders = _getRemindersFromPrefs();
    reminders.removeWhere((r) => recordsToDelete.contains(r.recordId));
    await _saveRemindersToPrefs(reminders);
    
    return initialCount - categories.length;
  }

  @override
  Future<int> insertRecord(Record record) async {
    final records = _getRecordsFromPrefs();
    final newRecord = record.copyWith(id: _nextRecordId++);
    records.add(newRecord);
    await _saveRecordsToPrefs(records);
    return newRecord.id!;
  }

  @override
  Future<List<Record>> getRecords() async {
    final records = _getRecordsFromPrefs();
    records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return records;
  }

  @override
  Future<List<Record>> getRecordsByCategory(int categoryId) async {
    final records = _getRecordsFromPrefs();
    final filtered = records.where((r) => r.categoryId == categoryId).toList();
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  @override
  Future<Record?> getRecordById(int id) async {
    final records = _getRecordsFromPrefs();
    try {
      return records.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<int> updateRecord(Record record) async {
    final records = _getRecordsFromPrefs();
    final index = records.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      records[index] = record.copyWith(updatedAt: DateTime.now());
      await _saveRecordsToPrefs(records);
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteRecord(int id) async {
    final records = _getRecordsFromPrefs();
    final initialCount = records.length;
    records.removeWhere((r) => r.id == id);
    await _saveRecordsToPrefs(records);
    
    final reminders = _getRemindersFromPrefs();
    reminders.removeWhere((r) => r.recordId == id);
    await _saveRemindersToPrefs(reminders);
    
    return initialCount - records.length;
  }

  @override
  Future<int> insertReminder(Reminder reminder) async {
    final reminders = _getRemindersFromPrefs();
    final newReminder = reminder.copyWith(id: _nextReminderId++);
    reminders.add(newReminder);
    await _saveRemindersToPrefs(reminders);
    return newReminder.id!;
  }

  @override
  Future<List<Reminder>> getReminders() async {
    final reminders = _getRemindersFromPrefs();
    reminders.sort((a, b) => a.startTime.compareTo(b.startTime));
    return reminders;
  }

  @override
  Future<List<Reminder>> getActiveReminders() async {
    final reminders = _getRemindersFromPrefs();
    final active = reminders.where((r) => r.isActive).toList();
    active.sort((a, b) => a.startTime.compareTo(b.startTime));
    return active;
  }

  @override
  Future<List<Reminder>> getRemindersByRecord(int recordId) async {
    final reminders = _getRemindersFromPrefs();
    final filtered = reminders.where((r) => r.recordId == recordId).toList();
    filtered.sort((a, b) => a.startTime.compareTo(b.startTime));
    return filtered;
  }

  @override
  Future<int> updateReminder(Reminder reminder) async {
    final reminders = _getRemindersFromPrefs();
    final index = reminders.indexWhere((r) => r.id == reminder.id);
    if (index != -1) {
      reminders[index] = reminder;
      await _saveRemindersToPrefs(reminders);
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteReminder(int id) async {
    final reminders = _getRemindersFromPrefs();
    final initialCount = reminders.length;
    reminders.removeWhere((r) => r.id == id);
    await _saveRemindersToPrefs(reminders);
    return initialCount - reminders.length;
  }
}
