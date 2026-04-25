import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import '../models/entry.dart';
import '../models/reminder.dart';
import '../models/user.dart';
import 'storage_service.dart';

class WebStorageService implements StorageService {
  static const String _usersKey = 'users';
  static const String _categoriesKey = 'categories';
  static const String _recordsKey = 'records';
  static const String _remindersKey = 'reminders';

  SharedPreferences? _prefs;
  int _nextUserId = 1;
  int _nextCategoryId = 1;
  int _nextRecordId = 1;
  int _nextReminderId = 1;
  bool _isInitialized = false;

  @override
  Future<void> init() async {
    if (_isInitialized) return;
    
    _prefs = await SharedPreferences.getInstance();
    
    if (_hasAnyData()) {
      _updateNextIds();
    } else {
      await _initializeEmptyStorage();
    }
    
    _isInitialized = true;
  }

  bool _hasAnyData() {
    if (_prefs == null) return false;
    
    final users = _prefs!.getStringList(_usersKey);
    final categories = _prefs!.getStringList(_categoriesKey);
    final records = _prefs!.getStringList(_recordsKey);
    final reminders = _prefs!.getStringList(_remindersKey);
    
    return (users != null && users.isNotEmpty) ||
           (categories != null && categories.isNotEmpty) ||
           (records != null && records.isNotEmpty) ||
           (reminders != null && reminders.isNotEmpty);
  }

  Future<void> _initializeEmptyStorage() async {
    _nextUserId = 1;
    _nextCategoryId = 1;
    _nextRecordId = 1;
    _nextReminderId = 1;

    final users = _prefs!.getStringList(_usersKey);
    final categories = _prefs!.getStringList(_categoriesKey);
    final records = _prefs!.getStringList(_recordsKey);
    final reminders = _prefs!.getStringList(_remindersKey);

    if (users == null) {
      await _prefs!.setStringList(_usersKey, []);
    }
    if (categories == null) {
      await _prefs!.setStringList(_categoriesKey, []);
    }
    if (records == null) {
      await _prefs!.setStringList(_recordsKey, []);
    }
    if (reminders == null) {
      await _prefs!.setStringList(_remindersKey, []);
    }
  }

  void _updateNextIds() {
    final users = _getUsersFromPrefs();
    if (users.isNotEmpty) {
      _nextUserId = users.map((u) => u.id ?? 0).reduce((a, b) => a > b ? a : b) + 1;
    }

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

  List<User> _getUsersFromPrefs() {
    final jsonStrings = _prefs!.getStringList(_usersKey) ?? [];
    return jsonStrings.map((s) {
      final map = json.decode(s) as Map<String, dynamic>;
      return User.fromMap(map);
    }).toList();
  }

  Future<void> _saveUsersToPrefs(List<User> users) async {
    final jsonStrings = users.map((u) => json.encode(u.toMap())).toList();
    await _prefs!.setStringList(_usersKey, jsonStrings);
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

  List<Entry> _getRecordsFromPrefs() {
    final jsonStrings = _prefs!.getStringList(_recordsKey) ?? [];
    return jsonStrings.map((s) {
      final map = json.decode(s) as Map<String, dynamic>;
      return Entry.fromMap(map);
    }).toList();
  }

  Future<void> _saveRecordsToPrefs(List<Entry> entries) async {
    final jsonStrings = entries.map((r) => json.encode(r.toMap())).toList();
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
  Future<int> insertUser(User user) async {
    await init();
    final users = _getUsersFromPrefs();
    final newUser = user.copyWith(id: _nextUserId++);
    users.add(newUser);
    await _saveUsersToPrefs(users);
    return newUser.id!;
  }

  @override
  Future<User?> getUserById(int id) async {
    await init();
    final users = _getUsersFromPrefs();
    try {
      return users.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<User?> getUserByUsername(String username) async {
    await init();
    final users = _getUsersFromPrefs();
    try {
      return users.firstWhere((u) => u.username.toLowerCase() == username.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  @override
  Future<int> updateUser(User user) async {
    await init();
    final users = _getUsersFromPrefs();
    final index = users.indexWhere((u) => u.id == user.id);
    if (index != -1) {
      users[index] = user.copyWith(updatedAt: DateTime.now());
      await _saveUsersToPrefs(users);
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteUser(int id) async {
    await init();
    final users = _getUsersFromPrefs();
    final initialCount = users.length;
    users.removeWhere((u) => u.id == id);
    await _saveUsersToPrefs(users);
    
    final categories = _getCategoriesFromPrefs();
    categories.removeWhere((c) => c.userId == id);
    await _saveCategoriesToPrefs(categories);
    
    final records = _getRecordsFromPrefs();
    records.removeWhere((r) => r.userId == id);
    await _saveRecordsToPrefs(records);
    
    final reminders = _getRemindersFromPrefs();
    reminders.removeWhere((r) => r.userId == id);
    await _saveRemindersToPrefs(reminders);
    
    return initialCount - users.length;
  }

  @override
  Future<int> insertCategory(Category category) async {
    await init();
    final categories = _getCategoriesFromPrefs();
    final newCategory = category.copyWith(id: _nextCategoryId++);
    categories.add(newCategory);
    await _saveCategoriesToPrefs(categories);
    return newCategory.id!;
  }

  @override
  Future<List<Category>> getCategories() async {
    await init();
    return _getCategoriesFromPrefs();
  }

  @override
  Future<List<Category>> getCategoriesByType(CategoryType type) async {
    await init();
    final categories = _getCategoriesFromPrefs();
    return categories.where((c) => c.type == type).toList();
  }

  @override
  Future<List<Category>> getCategoriesByUser(int? userId) async {
    await init();
    final categories = _getCategoriesFromPrefs();
    return categories.where((c) => c.userId == userId).toList();
  }

  @override
  Future<int> updateCategory(Category category) async {
    await init();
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
    await init();
    final categories = _getCategoriesFromPrefs();
    final initialCount = categories.length;
    categories.removeWhere((c) => c.id == id);
    await _saveCategoriesToPrefs(categories);
    
    final records = _getRecordsFromPrefs();
    final recordsToDelete = records.where((r) => r.categoryId == id).map((r) => r.id).toList();
    records.removeWhere((r) => r.categoryId == id);
    await _saveRecordsToPrefs(records);
    
    final reminders = _getRemindersFromPrefs();
    reminders.removeWhere((r) => recordsToDelete.contains(r.recordId) || r.categoryId == id);
    await _saveRemindersToPrefs(reminders);
    
    return initialCount - categories.length;
  }

  @override
  Future<int> insertRecord(Entry entry) async {
    await init();
    final records = _getRecordsFromPrefs();
    final newEntry = entry.copyWith(id: _nextRecordId++);
    records.add(newEntry);
    await _saveRecordsToPrefs(records);
    return newEntry.id!;
  }

  @override
  Future<List<Entry>> getRecords() async {
    await init();
    final records = _getRecordsFromPrefs();
    records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return records;
  }

  @override
  Future<List<Entry>> getRecordsByCategory(int categoryId) async {
    await init();
    final records = _getRecordsFromPrefs();
    final filtered = records.where((r) => r.categoryId == categoryId).toList();
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  @override
  Future<List<Entry>> getRecordsByUser(int? userId) async {
    await init();
    final records = _getRecordsFromPrefs();
    final filtered = records.where((r) => r.userId == userId).toList();
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return filtered;
  }

  @override
  Future<Entry?> getRecordById(int id) async {
    await init();
    final records = _getRecordsFromPrefs();
    try {
      return records.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<int> updateRecord(Entry entry) async {
    await init();
    final records = _getRecordsFromPrefs();
    final index = records.indexWhere((r) => r.id == entry.id);
    if (index != -1) {
      records[index] = entry.copyWith(updatedAt: DateTime.now());
      await _saveRecordsToPrefs(records);
      return 1;
    }
    return 0;
  }

  @override
  Future<int> deleteRecord(int id) async {
    await init();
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
    await init();
    final reminders = _getRemindersFromPrefs();
    final newReminder = reminder.copyWith(id: _nextReminderId++);
    reminders.add(newReminder);
    await _saveRemindersToPrefs(reminders);
    return newReminder.id!;
  }

  @override
  Future<List<Reminder>> getReminders() async {
    await init();
    final reminders = _getRemindersFromPrefs();
    reminders.sort((a, b) => a.startTime.compareTo(b.startTime));
    return reminders;
  }

  @override
  Future<List<Reminder>> getActiveReminders() async {
    await init();
    final reminders = _getRemindersFromPrefs();
    final active = reminders.where((r) => r.isActive).toList();
    active.sort((a, b) => a.startTime.compareTo(b.startTime));
    return active;
  }

  @override
  Future<List<Reminder>> getRemindersByRecord(int recordId) async {
    await init();
    final reminders = _getRemindersFromPrefs();
    final filtered = reminders.where((r) => r.recordId == recordId).toList();
    filtered.sort((a, b) => a.startTime.compareTo(b.startTime));
    return filtered;
  }

  @override
  Future<List<Reminder>> getRemindersByUser(int? userId) async {
    await init();
    final reminders = _getRemindersFromPrefs();
    final filtered = reminders.where((r) => r.userId == userId).toList();
    filtered.sort((a, b) => a.startTime.compareTo(b.startTime));
    return filtered;
  }

  @override
  Future<List<Reminder>> getIndependentRemindersByUser(int? userId) async {
    await init();
    final reminders = _getRemindersFromPrefs();
    final filtered = reminders.where((r) => r.userId == userId && r.recordId == null).toList();
    filtered.sort((a, b) => a.startTime.compareTo(b.startTime));
    return filtered;
  }

  @override
  Future<int> updateReminder(Reminder reminder) async {
    await init();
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
    await init();
    final reminders = _getRemindersFromPrefs();
    final initialCount = reminders.length;
    reminders.removeWhere((r) => r.id == id);
    await _saveRemindersToPrefs(reminders);
    return initialCount - reminders.length;
  }
}
