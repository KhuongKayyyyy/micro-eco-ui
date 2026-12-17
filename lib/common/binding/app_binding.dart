import 'package:easy_localization/easy_localization.dart';
import 'package:ecommerce_app/common/services/compare_controller.dart';
import 'package:ecommerce_app/common/services/snack_bar_service.dart';
import 'package:ecommerce_app/common/theme/theme_service.dart';
import 'package:ecommerce_app/common/services/navigation_payload_store.dart';
import 'package:ecommerce_app/data/auth/auth_session.dart';
import 'package:ecommerce_app/data/dio/dio_service.dart';
import 'package:ecommerce_app/data/service/auth_service.dart';
import 'package:get/instance_manager.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ThemeService().init(), fenix: true);
    Get.lazyPut(() => DioService(), fenix: true);
    Get.lazyPut(() => NavigationPayloadStore(), fenix: true);
    Get.lazyPut(() => AuthService(), fenix: true);
    Get.put(CompareController(), permanent: true);

    // Single app-level listener: a signed-in user lost the session.
    if (Get.isRegistered<AuthSession>()) {
      Get.find<AuthSession>().sessionExpired.listen((event) {
        if (event.wasLoggedIn) {
          SnackBarService.showSnackBar(tr('auth.sessionExpired'));
        }
      });
    }
  }
}
