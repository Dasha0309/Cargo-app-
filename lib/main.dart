import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/cargo_repository.dart';
import 'data/user_repository.dart';

/// Апп эндээс эхэлнэ. Сан, repository-г үүсгээд аппыг ажиллуулна.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  runApp(
    CargoApp(
      users: UserRepository(database),
      cargos: CargoRepository(database),
    ),
  );
}
