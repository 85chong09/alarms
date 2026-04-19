import '../services/storage_service.dart';
import '../services/web_storage_service.dart';

bool get isWeb => true;
bool get isMobile => false;
bool get isDesktop => false;
bool get isAndroid => false;
bool get isIOS => false;
bool get isWindows => false;
bool get isMacOS => false;
bool get isLinux => false;

StorageService createStorageService() => WebStorageService();
