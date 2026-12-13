import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'data/local_store.dart';
import 'services/limit_notifier.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  final store = await LocalStore.open();
  final state = AppState(store, notifier: await LocalLimitNotifier.create());
  runApp(DrinkAlertApp(state: state));
  await state.syncNotification();
}
