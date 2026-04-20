import 'dart:io';

import 'package:flutter/foundation.dart' hide Category;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../models/category.dart';
import '../models/record.dart';
import '../models/reminder.dart';
import '../models/user.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../utils/platform_utils.dart' as platform;

class ReminderProvider with ChangeNotifier {
  final StorageService _storageService;
  final NotificationService _notificationService = NotificationService();
  final ImagePicker _imagePicker = ImagePicker();

  User? _currentUser;
  List<Category> _categories = [];
  List<Record> _records = [];
  List<Reminder> _reminders = [];
  bool _isInitialized = false;
  String? _initializationError;

  List<Category> get categories => List.unmodifiable(_categories);
  List<Record> get records => List.unmodifiable(_records);
  List<Reminder> get reminders => List.unmodifiable(_reminders);
  bool get isInitialized => _isInitialized;
  String? get initializationError => _initializationError;
  bool get isWeb => platform.isWeb;
  bool get supportsNotifications => !platform.isWeb;
  User? get currentUser => _currentUser;
  int? get currentUserId => _currentUser?.id;

  ReminderProvider({required StorageService storageService})
      : _storageService = storageService {
    _initialize();
  }

  void setCurrentUser(User? user) {
    _currentUser = user;
    _loadAllData();
  }

  Future<void> _initialize() async {
    try {
      await _storageService.init();
      _isInitialized = true;
      _initializationError = null;
    } catch (e) {
      _initializationError = e.toString();
      debugPrint('初始化失败: $e');
    } finally {
      notifyListeners();
    }
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _loadCategories(),
      _loadRecords(),
      _loadReminders(),
    ]);
  }

  Future<void> _loadCategories() async {
    if (_currentUser != null) {
      _categories = await _storageService.getCategoriesByUser(_currentUser!.id);
    } else {
      _categories = await _storageService.getCategories();
    }
    notifyListeners();
  }

  Future<void> _loadRecords() async {
    if (_currentUser != null) {
      _records = await _storageService.getRecordsByUser(_currentUser!.id);
    } else {
      _records = await _storageService.getRecords();
    }
    notifyListeners();
  }

  Future<void> _loadReminders() async {
    if (_currentUser != null) {
      _reminders = await _storageService.getRemindersByUser(_currentUser!.id);
    } else {
      _reminders = await _storageService.getReminders();
    }
    notifyListeners();
  }

  Future<void> ensureDefaultCategories() async {
    if (_currentUser == null) return;
    if (_categories.isNotEmpty) return;

    final defaultCategories = [
      Category(
        userId: _currentUser!.id,
        name: '绿植',
        type: CategoryType.plant,
        icon: '🌿',
        colorValue: 0xFF4CAF50,
      ),
      Category(
        userId: _currentUser!.id,
        name: '花卉',
        type: CategoryType.plant,
        icon: '🌸',
        colorValue: 0xFFE91E63,
      ),
      Category(
        userId: _currentUser!.id,
        name: '宠物',
        type: CategoryType.animal,
        icon: '🐕',
        colorValue: 0xFFFF9800,
      ),
      Category(
        userId: _currentUser!.id,
        name: '家人',
        type: CategoryType.person,
        icon: '👨‍👩‍👧',
        colorValue: 0xFF2196F3,
      ),
      Category(
        userId: _currentUser!.id,
        name: '自己',
        type: CategoryType.person,
        icon: '🧑',
        colorValue: 0xFF9C27B0,
      ),
    ];

    for (var category in defaultCategories) {
      await addCategory(category);
    }
  }

  Future<String?> pickImage() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      if (platform.isWeb) {
        return pickedFile.path;
      }

      return _saveImageToAppDirectory(pickedFile);
    } catch (e) {
      debugPrint('选择图片失败: $e');
      return null;
    }
  }

  Future<String?> takePhoto() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return null;

      if (platform.isWeb) {
        return pickedFile.path;
      }

      return _saveImageToAppDirectory(pickedFile);
    } catch (e) {
      debugPrint('拍照失败: $e');
      return null;
    }
  }

  Future<String> _saveImageToAppDirectory(XFile pickedFile) async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String imagesDir = '${appDir.path}/images';
    
    await Directory(imagesDir).create(recursive: true);
    
    final String fileName = '${const Uuid().v4()}${extension(pickedFile.path)}';
    final String newPath = '$imagesDir/$fileName';
    
    final File originalFile = File(pickedFile.path);
    await originalFile.copy(newPath);
    
    return newPath;
  }

  Future<void> deleteImage(String? imagePath) async {
    if (imagePath == null || platform.isWeb) return;
    
    try {
      final File file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('删除图片失败: $e');
    }
  }

  Future<void> addCategory(Category category) async {
    final categoryWithUser = category.copyWith(userId: currentUserId);
    await _storageService.insertCategory(categoryWithUser);
    await _loadCategories();
  }

  Future<void> updateCategory(Category category) async {
    await _storageService.updateCategory(category);
    await _loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _storageService.deleteCategory(id);
    await _loadCategories();
    await _loadRecords();
  }

  Future<void> addRecord(Record record) async {
    final recordWithUser = record.copyWith(userId: currentUserId);
    await _storageService.insertRecord(recordWithUser);
    await _loadRecords();
  }

  Future<void> updateRecord(Record record) async {
    await _storageService.updateRecord(record);
    await _loadRecords();
  }

  Future<void> deleteRecord(int id) async {
    final record = await _storageService.getRecordById(id);
    if (record != null && record.imagePath != null) {
      await deleteImage(record.imagePath);
    }
    
    await _storageService.deleteRecord(id);
    await _loadRecords();
    await _loadReminders();
  }

  Future<void> addReminder(Reminder reminder) async {
    final reminderWithUser = reminder.copyWith(userId: currentUserId);
    final id = await _storageService.insertReminder(reminderWithUser);
    await _loadReminders();
    
    if (reminder.isActive && supportsNotifications) {
      try {
        final reminderWithId = reminderWithUser.copyWith(id: id);
        await _notificationService.scheduleNotification(reminderWithId);
      } catch (e) {
        debugPrint('调度通知失败: $e');
      }
    }
  }

  Future<void> updateReminder(Reminder reminder) async {
    await _storageService.updateReminder(reminder);
    await _loadReminders();
    
    if (supportsNotifications) {
      try {
        await _notificationService.rescheduleNotification(reminder);
      } catch (e) {
        debugPrint('重新调度通知失败: $e');
      }
    }
  }

  Future<void> deleteReminder(int id) async {
    if (supportsNotifications) {
      try {
        await _notificationService.cancelNotification(id);
      } catch (e) {
        debugPrint('取消通知失败: $e');
      }
    }
    
    await _storageService.deleteReminder(id);
    await _loadReminders();
  }

  Future<void> toggleReminderActive(Reminder reminder) async {
    final updatedReminder = reminder.copyWith(isActive: !reminder.isActive);
    await updateReminder(updatedReminder);
  }

  Future<void> updateReminderLastTriggered(int reminderId) async {
    final reminder = getReminderById(reminderId);
    if (reminder == null) return;

    final updatedReminder = reminder.copyWith(lastTriggered: DateTime.now());
    await _storageService.updateReminder(updatedReminder);
    await _loadReminders();
  }

  Future<void> checkAndUpdateTriggeredReminders() async {
    final now = DateTime.now();
    
    for (final reminder in _reminders) {
      if (!reminder.isActive) continue;
      
      if (reminder.lastTriggered == null) {
        if (reminder.startTime.isBefore(now)) {
          final updatedReminder = reminder.copyWith(lastTriggered: reminder.startTime);
          await _storageService.updateReminder(updatedReminder);
        }
      } else {
        DateTime nextTrigger = reminder.lastTriggered!;
        while (nextTrigger.isBefore(now)) {
          nextTrigger = nextTrigger.add(reminder.repeatDuration);
        }
        
        if (nextTrigger.isAfter(now)) {
          DateTime checkTime = reminder.lastTriggered!.add(reminder.repeatDuration);
          while (checkTime.isBefore(now)) {
            final updatedReminder = reminder.copyWith(lastTriggered: checkTime);
            await _storageService.updateReminder(updatedReminder);
            checkTime = checkTime.add(reminder.repeatDuration);
          }
        }
      }
    }
    
    await _loadReminders();
  }

  List<Category> getCategoriesByType(CategoryType type) {
    return _categories.where((Category category) => category.type == type).toList();
  }

  List<Record> getRecordsByCategory(int categoryId) {
    return _records.where((Record record) => record.categoryId == categoryId).toList();
  }

  List<Reminder> getRemindersByRecord(int recordId) {
    return _reminders.where((Reminder reminder) => reminder.recordId == recordId).toList();
  }

  List<Reminder> getIndependentReminders() {
    return _reminders.where((Reminder reminder) => reminder.recordId == null).toList();
  }

  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((Category category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  Record? getRecordById(int id) {
    try {
      return _records.firstWhere((Record record) => record.id == id);
    } catch (e) {
      return null;
    }
  }

  Reminder? getReminderById(int id) {
    try {
      return _reminders.firstWhere((Reminder reminder) => reminder.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> refreshData() async {
    await _loadAllData();
  }

  Future<void> retryInitialization() async {
    _isInitialized = false;
    _initializationError = null;
    notifyListeners();
    await _initialize();
  }
}
