import 'package:integration_test/integration_test.dart';

import '../test/clear_marks_store_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  clearMarksStoreProof(native: true);
}
