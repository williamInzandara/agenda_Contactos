
import 'package:hive_flutter/hive_flutter.dart';

class HiveConfig {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox('settings');
    await Hive.openBox('favorites'); // guarda IDs de contactos favoritos
  }

  static Box get settings => Hive.box('settings');
  static Box get favorites => Hive.box('favorites');
}
