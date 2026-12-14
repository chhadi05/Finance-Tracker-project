import 'package:get/get.dart';

import '../controllers/transaction_form_controller.dart';
import '../views/home_view.dart';
import '../views/transaction_form_view.dart';

abstract class Routes {
  static const home = '/';
  static const form = '/transaction';
}

class AppPages {
  AppPages._();

  static final pages = [
    GetPage(name: Routes.home, page: () => const HomeView()),
    GetPage(
      name: Routes.form,
      page: () => const TransactionFormView(),
      // A fresh form controller each time the page opens; GetX disposes it on close.
      binding: BindingsBuilder(() {
        Get.put(TransactionFormController());
      }),
      transition: Transition.downToUp,
    ),
  ];
}
