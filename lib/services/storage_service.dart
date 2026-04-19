import '../models/category.dart';
import '../models/record.dart';
import '../models/reminder.dart';

abstract class StorageService {
  Future<void> init();
  Future<void> close();

  Future<int> insertCategory(Category category);
  Future<List<Category>> getCategories();
  Future<List<Category>> getCategoriesByType(CategoryType type);
  Future<int> updateCategory(Category category);
  Future<int> deleteCategory(int id);

  Future<int> insertRecord(Record record);
  Future<List<Record>> getRecords();
  Future<List<Record>> getRecordsByCategory(int categoryId);
  Future<Record?> getRecordById(int id);
  Future<int> updateRecord(Record record);
  Future<int> deleteRecord(int id);

  Future<int> insertReminder(Reminder reminder);
  Future<List<Reminder>> getReminders();
  Future<List<Reminder>> getActiveReminders();
  Future<List<Reminder>> getRemindersByRecord(int recordId);
  Future<int> updateReminder(Reminder reminder);
  Future<int> deleteReminder(int id);
}
