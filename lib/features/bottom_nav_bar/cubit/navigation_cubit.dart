import 'package:fayouma/core/logger/talker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NavigationCubit extends Cubit<int> {
  NavigationCubit() : super(0);

  void updateIndex(int newIndex) {
    MyTalker.instance.talker.info("index : $newIndex");
    emit(newIndex);
  }
}
