import 'package:get/get.dart';

import '../controllers/app_controllers.dart';
import '../controllers/statistics_controller.dart';
import '../controllers/transaction_controller.dart';
import '../services/transaction_repository.dart';

/// Controllers that live for the whole app.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      TransactionController(GetStorageTransactionRepository(), seedOnFirstRun: true),
      permanent: true,
    );
    Get.put(StatisticsController(), permanent: true);
    Get.put(NavController(), permanent: true);
    Get.put(ThemeController(), permanent: true);
  }
}
