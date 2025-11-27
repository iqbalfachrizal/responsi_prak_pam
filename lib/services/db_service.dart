import 'package:path_provider/path_provider.dart';
//import 'dart:io';
import 'package:path/path.dart' as p;

class DbService {
  static Future<String> getAppDocPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  static Future<String> localFilePath(String filename) async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, filename);
  }
}
