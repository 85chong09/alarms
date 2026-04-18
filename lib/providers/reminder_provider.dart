import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/record.dart';
import '../models/reminder.dart';
import '../services/notification_service.dart';

class ReminderProvider with ChangeNotifier {
  final DatabaseHelper _databaseHelper;
  final NotificationService _notificationService = NotificationService();
  final ImagePicker _imagePicker = ImagePicker();

  List<Category> _categories = [];
  List<Record> _records = [];
  List<Reminder> _reminders = [];

  List<Category> get categories => List.unmodifiable(_categories);
  List<Record> get records => List.unmodifiable(_records);
  List<Reminder> get reminders => List.unmodifiable(_reminders);

  ReminderProvider({required DatabaseHelper databaseHelper})
      : _databaseHelper = databaseHelper {
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _loadCategories(),
      _loadRecords(),
      _loadReminders(),
    ]);
  }

  Future<void> _loadCategories() async {
    _categories = await _databaseHelper.getCategories();
    notifyListeners();
  }

  Future<void> _loadRecords() async {
    _records = await _databaseHelper.getRecords();
    notifyListeners();
  }

  Future<void> _loadReminders() async {
    _reminders = await _databaseHelper.getReminders();
    notifyListeners();
  }

  Future<void> addCategory(Category category) async {
    final id = await _databaseHelper.insertCategory(category);
    await _loadCategories();
  }

  Future<void> updateCategory(Category category) async {
    await _databaseHelper.updateCategory(category);
    await _loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _databaseHelper.deleteCategory(id);
    await _loadCategories();
    await _loadRecords();
  }

  Future<String?> pickImage() async {
    final XFile? pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile == null) return null;

    return _saveImageToAppDirectory(pickedFile);
  }

  Future<String?> takePhoto() async {
    final XFile? pickedFile = await _imagePicker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (pickedFile == null) return null;

    return _saveImageToAppDirectory(pickedFile);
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
    if (imagePath == null) return;
    
    final File file = File(imagePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> addRecord(Record record) async {
    final id = await _databaseHelper.insertRecord(record);
    await _loadRecords();
  }

  Future<void> updateRecord(Record record) async {
    await _databaseHelper.updateRecord(record);
    await _loadRecords();
  }

  Future<void> deleteRecord(int id) async {
    final record = await _databaseHelper.getRecordById(id);
    if (record != null && record.imagePath != null) {
      await deleteImage(record.imagePath);
    }
    
    await _databaseHelper.deleteRecord(id);
    await _loadRecords();
    await _loadReminders();
  }

  Future<void> addReminder(Reminder reminder) async {
    final id = await _databaseHelper.insertReminder(reminder);
    await _loadReminders();
    
    if (reminder.isActive) {
      final reminderWithId = reminder.copyWith(id: id);
      await _notificationService.scheduleNotification(reminderWithId);
    }
  }

  Future<void> updateReminder(Reminder reminder) async {
    await _databaseHelper.updateReminder(reminder);
    await _loadReminders();
    
    await _notificationService.rescheduleNotification(reminder);
  }

  Future<void> deleteReminder(int id) async {
    await _notificationService.cancelNotification(id);
    await _databaseHelper.deleteReminder(id);
    await _loadReminders();
  }

  Future<void> toggleReminderActive(Reminder reminder) async {
    final updatedReminder = reminder.copyWith(isActive: !reminder.isActive);
    await updateReminder(updatedReminder);
  }

  List<Category> getCategoriesByType(CategoryType type) {
    return _categories.where((category) => category.type == type).toList();
  }

  List<Record> getRecordsByCategory(int categoryId) {
    return _records.where((record) => record.categoryId == categoryId).toList();
  }

  List<Reminder> getRemindersByRecord(int recordId) {
    return _reminders.where((reminder) => reminder.recordId == recordId).toList();
  }

  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((category) => category.id == id);
    } catch (e) {
      return null;
    }
  }

  Record? getRecordById(int id) {
    try {
      return _records.firstWhere((record) => record.id == id);
    } catch (e) {
      return null;
    }
  }

  Reminder? getReminderById(int id) {
    try {
      return _reminders.firstWhere((reminder) => reminder.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> refreshData() async {
    await _loadAllData();
  }
}
