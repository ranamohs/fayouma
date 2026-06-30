import 'package:fayouma/core/logger/talker.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'di_manager.config.dart';

// flutter packages pub run build_runner watch
final getIt = GetIt.instance;

@InjectableInit()
void configureDependencies() {
  getIt.init();
  MyTalker.instance.info("Dependency Manager initialized successfully");
}
