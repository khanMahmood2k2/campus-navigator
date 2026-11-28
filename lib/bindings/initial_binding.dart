import 'package:get/get.dart';
import '../controllers/admin_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/navigation_controller.dart';
import '../repositories/campus_repository.dart';
import '../repositories/firebase_campus_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // 1. Repositories (Initialize immediately so data is ready)
    // Using Firebase for shared data sync across the app.
    Get.put<CampusRepository>(FirebaseCampusRepository(), permanent: true);

    // 2. AuthController (Initialize immediately to check roles/auth state before routing)
    Get.put<AuthController>(AuthController(), permanent: true);

    // 3. Dashboards (Lazy load to keep startup fast)
    Get.lazyPut<AdminController>(() => AdminController(), fenix: true);
    Get.lazyPut<NavigationController>(() => NavigationController(), fenix: true);
  }
}
