
import 'package:fayouma/core/logger/talker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TalkerBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    MyTalker.instance.talker.log('Bloc event: ${bloc.runtimeType} -> $event');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    MyTalker.instance.talker.log('Bloc change: ${bloc.runtimeType} -> $change');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    MyTalker.instance.talker
        .handle(error, stackTrace, 'Bloc error in ${bloc.runtimeType}');
  }
}
