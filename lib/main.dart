import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/app_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final appDatabase = AppDatabase();
  runApp(CargoApp(initialize: () => appDatabase.database));
}
