import 'package:memora/application/services/app_services.dart';
import 'package:memora/infrastructure/services/firebase_app_services.dart';

class AppServicesFactory {
  static AppServices create() => FirebaseAppServices();
}
